using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;

namespace Thiyabi.Api.Infrastructure.Idempotency;

/// <summary>
/// Safe retries (docs/03-api.md): a phone that lost the network sends the same request again with the same
/// Idempotency-Key, and gets the first answer back without the work happening twice.
/// An operation opts in with <see cref="WithIdempotency{TBuilder}"/>; the contract marks the same operations.
/// </summary>
public static class Idempotency
{
    public const string Header = "Idempotency-Key";
    public static readonly TimeSpan KeptFor = TimeSpan.FromHours(48);

    /// <summary>No request takes this long: a key still without an answer belongs to one that died with the server.</summary>
    public static readonly TimeSpan GivenUpAfter = TimeSpan.FromMinutes(3);

    private sealed record Marker;

    private sealed record Kept(byte[] RequestHash, int? ResponseCode, string? ResponseBody);

    public static TBuilder WithIdempotency<TBuilder>(this TBuilder builder)
        where TBuilder : IEndpointConventionBuilder => builder.WithMetadata(new Marker());

    /// <summary>After routing and sign-in, before the handlers.</summary>
    public static WebApplication UseIdempotency(this WebApplication app)
    {
        app.Use(async (context, next) =>
        {
            if (context.GetEndpoint()?.Metadata.GetMetadata<Marker>() is null)
            {
                await next(context);
                return;
            }

            await Handle(context, next);
        });
        return app;
    }

    private static async Task Handle(HttpContext context, RequestDelegate next)
    {
        var cancellationToken = context.RequestAborted;
        if (UserId(context.User) is not { } userId)
        {
            await Problems.Refuse(StatusCodes.Status401Unauthorized, ErrorCodes.Unauthenticated, "Sign in first")
                .ExecuteAsync(context);
            return;
        }

        if (!Guid.TryParse(context.Request.Headers[Header], out var key))
        {
            await Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Idempotency-Key must be a UUID",
                    new Dictionary<string, string[]> { [Header] = ["required_uuid"] })
                .ExecuteAsync(context);
            return;
        }

        var hash = await RequestHash(context.Request, cancellationToken);
        var db = context.RequestServices.GetRequiredService<ThiyabiDb>();
        var now = context.RequestServices.GetRequiredService<TimeProvider>().GetUtcNow();

        // One guarded statement claims the key: a new key, one kept longer than 48 hours, or one whose request died half way.
        var claimed = await db.Database.ExecuteSqlInterpolatedAsync($"""
            insert into idempotency_keys (user_id, key, request_hash, created_at)
            values ({userId}, {key}, {hash}, {now})
            on conflict (user_id, key) do update
              set request_hash = excluded.request_hash, response_code = null, response_body = null, created_at = excluded.created_at
              where idempotency_keys.created_at < {now - KeptFor}
                or (idempotency_keys.response_code is null and idempotency_keys.request_hash = excluded.request_hash
                    and idempotency_keys.created_at < {now - GivenUpAfter})
            """, cancellationToken) == 1;

        if (!claimed)
        {
            await Replay(context, db, userId, key, hash, cancellationToken);
            return;
        }

        await RunAndKeep(context, next, db, userId, key);
    }

    private static async Task Replay(HttpContext context, ThiyabiDb db, Guid userId, Guid key, byte[] hash, CancellationToken cancellationToken)
    {
        var kept = await db.Database.SqlQuery<Kept>($"""
            select request_hash as "RequestHash", response_code as "ResponseCode", response_body::text as "ResponseBody"
            from idempotency_keys where user_id = {userId} and key = {key}
            """).SingleOrDefaultAsync(cancellationToken);

        if (kept is null)
        {
            // Released by a failed first attempt between our two statements: the client simply retries.
            await Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.WorkInProgress, "Try again in a second")
                .ExecuteAsync(context);
        }
        else if (!CryptographicOperations.FixedTimeEquals(kept.RequestHash, hash))
        {
            await Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.IdempotencyConflict, "Key reused for another request")
                .ExecuteAsync(context);
        }
        else if (kept.ResponseCode is not { } status)
        {
            await Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.WorkInProgress, "Try again in a second")
                .ExecuteAsync(context);
        }
        else
        {
            // The same JSON as the first answer; jsonb may have reordered its keys.
            context.Response.StatusCode = status;
            if (kept.ResponseBody is { } body)
            {
                context.Response.ContentType = status >= 400 ? "application/problem+json" : "application/json";
                await context.Response.WriteAsync(body, cancellationToken);
            }
        }
    }

    private static async Task RunAndKeep(HttpContext context, RequestDelegate next, ThiyabiDb db, Guid userId, Guid key)
    {
        var original = context.Response.Body;
        using var captured = new MemoryStream();
        context.Response.Body = captured;
        try
        {
            await next(context);
        }
        catch
        {
            await Release(db, userId, key);
            throw;
        }
        finally
        {
            context.Response.Body = original;
        }

        var status = context.Response.StatusCode;
        if (status >= 500)
        {
            await Release(db, userId, key); // nothing was done for good: the retry runs again
        }
        else
        {
            var body = captured.Length == 0 ? null : Encoding.UTF8.GetString(captured.GetBuffer(), 0, (int)captured.Length);
            if (body is not null && !IsJson(body))
            {
                body = null;
            }

            await db.Database.ExecuteSqlInterpolatedAsync($"""
                update idempotency_keys set response_code = {status}, response_body = {body}::jsonb
                where user_id = {userId} and key = {key}
                """, CancellationToken.None);
        }

        captured.Position = 0;
        await captured.CopyToAsync(original, CancellationToken.None);
    }

    private static Task Release(ThiyabiDb db, Guid userId, Guid key) =>
        db.Database.ExecuteSqlInterpolatedAsync(
            $"delete from idempotency_keys where user_id = {userId} and key = {key}", CancellationToken.None);

    // Same key with another method, path, query or body is another request.
    private static async Task<byte[]> RequestHash(HttpRequest request, CancellationToken cancellationToken)
    {
        request.EnableBuffering();
        using var sha = IncrementalHash.CreateHash(HashAlgorithmName.SHA256);
        sha.AppendData(Encoding.UTF8.GetBytes($"{request.Method} {request.Path}{request.QueryString}\n"));

        var buffer = new byte[8192];
        int read;
        while ((read = await request.Body.ReadAsync(buffer, cancellationToken)) > 0)
        {
            sha.AppendData(buffer, 0, read);
        }

        request.Body.Position = 0;
        return sha.GetHashAndReset();
    }

    private static Guid? UserId(ClaimsPrincipal user) =>
        Guid.TryParse(user.FindFirstValue("sub") ?? user.FindFirstValue(ClaimTypes.NameIdentifier), out var id) ? id : null;

    private static bool IsJson(string body)
    {
        try
        {
            using var _ = JsonDocument.Parse(body);
            return true;
        }
        catch (JsonException)
        {
            return false;
        }
    }
}
