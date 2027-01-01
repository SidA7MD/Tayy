using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;

namespace Thiyabi.Api.Modules.SignIn;

/// <summary>Contract: PinLogin.</summary>
public sealed record PinLogin(string? App, string? Phone, string? Pin, DeviceInfo? Device);

/// <summary>Contract: PinLoginResult.</summary>
public sealed record PinLoginResult(Tokens Tokens, bool MustChangePin);

/// <summary>Contract: PinChange.</summary>
public sealed record PinChange(string? CurrentPin, string? NewPin);

/// <summary>
/// pinLogin and changePin, for drivers and laundries. Five wrong PINs lock the account for 15 minutes. With a PIN that was
/// handed over, only changePin works: the app policies refuse the rest.
/// </summary>
public static class PinEndpoints
{
    public static RouteGroupBuilder MapPins(this RouteGroupBuilder auth)
    {
        auth.MapPost("/pin", Login).WithName("pinLogin").RequireRateLimiting(CodeEndpoints.RateLimit);
        auth.MapPost("/pin/change", Change).WithName("changePin").RequireAuthorization(Auth.Staff);
        return auth;
    }

    private static async Task<Results<Ok<PinLoginResult>, ProblemHttpResult>> Login(
        PinLogin body, HttpContext http, ThiyabiDb db, Sessions sessions, TimeProvider time, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        if (body.App is not (Auth.Apps.Driver or Auth.Apps.Laundry)) errors["app"] = ["one_of:driver,laundry"];
        if (body.Phone is null || !CodeEndpoints.Phone().IsMatch(body.Phone)) errors["phone"] = ["mauritanian_phone"];
        if (!Pins.IsPin(body.Pin)) errors["pin"] = ["digits:6"];
        CodeEndpoints.AddDeviceErrors(body.Device, errors);
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        var now = time.GetUtcNow();
        var account = await db.Users.AsNoTracking()
            .Where(u => u.Kind == body.App && u.Phone == body.Phone && u.Status != "deleted")
            .Join(db.Credentials, u => u.Id, c => c.UserId, (u, c) => new { u.Id, u.Status, c.SecretHash, c.MustChange, c.LockedUntil })
            .SingleOrDefaultAsync(cancellationToken);
        if (account?.LockedUntil > now.UtcDateTime)
        {
            return Problems.Refuse(StatusCodes.Status403Forbidden, ErrorCodes.AccountLocked, "Locked for 15 minutes");
        }

        // Verify runs even for an unknown phone, so the answer takes as long and says the same.
        if (!Passwords.Verify(body.Pin!, account?.SecretHash))
        {
            if (account is not null)
            {
                await SignInFailures.RecordAsync(db, account.Id, now, cancellationToken);
            }

            return Wrong();
        }

        if (account!.Status != "active")
        {
            return Problems.Refuse(StatusCodes.Status403Forbidden, ErrorCodes.AccountLocked, "This account is blocked");
        }

        await db.Database.ExecuteSqlInterpolatedAsync(
            $"update credentials set failed_attempts = 0, locked_until = null where user_id = {account.Id}", cancellationToken);
        var tokens = sessions.Start(account.Id, body.App!, body.Device!, http.Connection.RemoteIpAddress);
        await db.SaveChangesAsync(cancellationToken);
        return TypedResults.Ok(new PinLoginResult(tokens, account.MustChange));
    }

    private static async Task<Results<NoContent, ProblemHttpResult>> Change(
        PinChange body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        if (!Pins.IsPin(body.CurrentPin)) errors["currentPin"] = ["digits:6"];
        if (!Pins.IsPin(body.NewPin)) errors["newPin"] = ["digits:6"];
        else if (body.NewPin == body.CurrentPin) errors["newPin"] = ["same"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        var now = time.GetUtcNow();
        var userId = Sessions.UserId(user);
        var known = await db.Credentials.AsNoTracking().SingleOrDefaultAsync(c => c.UserId == userId, cancellationToken);
        if (known?.LockedUntil > now.UtcDateTime)
        {
            return Wrong(); // the contract has no account_locked here
        }

        if (!Passwords.Verify(body.CurrentPin!, known?.SecretHash))
        {
            await SignInFailures.RecordAsync(db, userId, now, cancellationToken);
            return Wrong();
        }

        if (Pins.TooSimple(body.NewPin!))
        {
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.PinTooSimple, "Too easy to guess");
        }

        var hash = Passwords.Hash(body.NewPin!);
        var sessionId = Guid.Parse(user.FindFirstValue("sid")!);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);

        // Guarded by the PIN that was just checked: a PIN reset from the admin at the same moment wins.
        var changed = await db.Database.ExecuteSqlInterpolatedAsync($"""
            update credentials set secret_hash = {hash}, must_change = false, failed_attempts = 0, updated_at = {now.UtcDateTime}
            where user_id = {userId} and secret_hash = {known!.SecretHash}
            """, cancellationToken) == 1;
        if (!changed)
        {
            return Wrong();
        }

        await db.Database.ExecuteSqlInterpolatedAsync($"""
            update sessions set revoked_at = {now.UtcDateTime} where user_id = {userId} and id <> {sessionId} and revoked_at is null
            """, cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.NoContent();
    }

    private static ProblemHttpResult Wrong() =>
        Problems.Refuse(StatusCodes.Status401Unauthorized, ErrorCodes.CredentialsInvalid, "Wrong phone or PIN");

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
}
