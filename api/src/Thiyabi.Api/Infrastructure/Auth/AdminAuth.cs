using System.Buffers.Text;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using System.Text.Encodings.Web;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;

namespace Thiyabi.Api.Infrastructure.Auth;

/// <summary>
/// The admin signs in with a password and an authenticator code, and the browser gets a cookie, never a token
/// (docs/04-web.md, "Cookie, not storage"): HttpOnly, Secure, SameSite=Strict. It lasts 12 hours, or 2 hours
/// without activity. Every change also sends X-CSRF-Token, which only a page that read the session knows.
/// </summary>
public static class AdminAuth
{
    public const string Scheme = "admin";
    public const string Policy = "admin";
    public const string Cookie = "__Host-thiyabi";
    public const string CsrfHeader = "X-CSRF-Token";
    public static readonly TimeSpan Lifetime = TimeSpan.FromHours(12);
    public static readonly TimeSpan IdleLimit = TimeSpan.FromHours(2);

    public static IServiceCollection AddAdminAuth(this IServiceCollection services, IConfiguration configuration)
    {
        // Encrypts authenticator secrets. The API and the "admin" command share the keys, on disk.
        var protection = services.AddDataProtection().SetApplicationName("thiyabi");
        if (configuration["DataProtection:KeysPath"] is { Length: > 0 } path)
        {
            protection.PersistKeysToFileSystem(new DirectoryInfo(path));
        }

        services.AddAuthentication().AddScheme<AuthenticationSchemeOptions, CookieHandler>(Scheme, null);
        services.AddAuthorizationBuilder().AddPolicy(Policy, policy => policy
            .AddAuthenticationSchemes(Scheme)
            .RequireClaim("app", Scheme));
        services.AddScoped<AdminSessions>();
        return services;
    }

    public static IDataProtector TotpProtector(this IDataProtectionProvider provider) => provider.CreateProtector("thiyabi.totp");

    /// <summary>After authorization: an admin change without the right X-CSRF-Token is refused.</summary>
    public static WebApplication UseAdminCsrf(this WebApplication app)
    {
        app.Use(async (context, next) =>
        {
            var unsafeMethod = !(HttpMethods.IsGet(context.Request.Method) || HttpMethods.IsHead(context.Request.Method)
                || HttpMethods.IsOptions(context.Request.Method));
            if (unsafeMethod && context.User.HasClaim("app", Scheme)
                && !CsrfMatches(context.Request.Cookies[Cookie], context.Request.Headers[CsrfHeader]))
            {
                await Problems.Refuse(StatusCodes.Status403Forbidden, ErrorCodes.Forbidden, "Missing or wrong X-CSRF-Token")
                    .ExecuteAsync(context);
                return;
            }

            await next(context);
        });
        return app;
    }

    /// <summary>Derived from the cookie's secret, so nothing is stored and a page on another site cannot know it.</summary>
    public static string CsrfFor(string cookie) =>
        Base64Url.EncodeToString(HMACSHA256.HashData(Encoding.UTF8.GetBytes(cookie), "csrf"u8));

    private static bool CsrfMatches(string? cookie, string? header) =>
        cookie is not null && header is not null
        && CryptographicOperations.FixedTimeEquals(Encoding.UTF8.GetBytes(CsrfFor(cookie)), Encoding.UTF8.GetBytes(header));

    internal static byte[]? HashOf(string? cookie)
    {
        var bytes = new byte[32];
        return cookie is not null && Base64Url.TryDecodeFromChars(cookie, bytes, out var written) && written == 32
            ? SHA256.HashData(bytes)
            : null;
    }

    private sealed class CookieHandler(
        IOptionsMonitor<AuthenticationSchemeOptions> options, ILoggerFactory logger, UrlEncoder encoder, ThiyabiDb db, TimeProvider time)
        : AuthenticationHandler<AuthenticationSchemeOptions>(options, logger, encoder)
    {
        protected override async Task<AuthenticateResult> HandleAuthenticateAsync()
        {
            if (HashOf(Request.Cookies[Cookie]) is not { } hash)
            {
                return AuthenticateResult.NoResult();
            }

            var now = time.GetUtcNow().UtcDateTime;
            var found = await db.Sessions.AsNoTracking()
                .Where(s => s.RefreshTokenHash == hash && s.App == AdminAuth.Scheme && s.RevokedAt == null
                    && s.ExpiresAt > now && s.LastUsedAt > now - IdleLimit)
                .Join(db.Users.Where(u => u.Kind == "admin" && u.Status == "active"), s => s.UserId, u => u.Id, (s, u) => new { s, u })
                .Join(db.AdminRoles, x => x.u.Id, r => r.UserId, (x, r) => new { Session = x.s, x.u.FullName, r.Role })
                .SingleOrDefaultAsync(Context.RequestAborted);
            if (found is null)
            {
                return AuthenticateResult.Fail("No live admin session.");
            }

            if (now - found.Session.LastUsedAt > TimeSpan.FromMinutes(1))
            {
                await db.Database.ExecuteSqlInterpolatedAsync(
                    $"update sessions set last_used_at = {now} where id = {found.Session.Id}", Context.RequestAborted);
            }

            Claim[] claims =
            [
                new("sub", found.Session.UserId.ToString()),
                new("app", AdminAuth.Scheme),
                new("sid", found.Session.Id.ToString()),
                new("name", found.FullName),
                new("role", found.Role),
                .. Permissions.OfRole[found.Role].Select(permission => new Claim("permission", permission)),
            ];
            var principal = new ClaimsPrincipal(new ClaimsIdentity(claims, AdminAuth.Scheme, "sub", "role"));
            return AuthenticateResult.Success(new AuthenticationTicket(principal, AdminAuth.Scheme));
        }
    }
}

/// <summary>Opens and ends admin sessions. The cookie holds 32 random bytes; the database keeps their SHA-256.</summary>
public sealed class AdminSessions(ThiyabiDb db, TimeProvider time)
{
    public string Start(Guid userId, string? deviceName, System.Net.IPAddress? ip, HttpResponse response)
    {
        var now = time.GetUtcNow();
        var secret = RandomNumberGenerator.GetBytes(32);
        var cookie = Base64Url.EncodeToString(secret);
        db.Sessions.Add(new Session
        {
            Id = Guid.CreateVersion7(now),
            UserId = userId,
            App = AdminAuth.Scheme,
            RefreshTokenHash = SHA256.HashData(secret),
            DeviceName = deviceName,
            Ip = ip,
            CreatedAt = now.UtcDateTime,
            LastUsedAt = now.UtcDateTime,
            ExpiresAt = (now + AdminAuth.Lifetime).UtcDateTime,
        });

        response.Cookies.Append(AdminAuth.Cookie, cookie, new CookieOptions
        {
            HttpOnly = true,
            Secure = true,
            SameSite = SameSiteMode.Strict,
            Path = "/",
            MaxAge = AdminAuth.Lifetime,
        });
        return cookie;
    }

    public async Task EndAsync(Guid sessionId, HttpResponse response, CancellationToken cancellationToken)
    {
        await db.Database.ExecuteSqlInterpolatedAsync(
            $"update sessions set revoked_at = {time.GetUtcNow().UtcDateTime} where id = {sessionId} and revoked_at is null", cancellationToken);
        response.Cookies.Delete(AdminAuth.Cookie, new CookieOptions { HttpOnly = true, Secure = true, SameSite = SameSiteMode.Strict, Path = "/" });
    }
}
