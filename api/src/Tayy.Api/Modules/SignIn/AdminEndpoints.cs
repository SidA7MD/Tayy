using System.Security.Claims;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using Tayy.Api.Infrastructure.Auth;
using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Infrastructure.Errors;

namespace Tayy.Api.Modules.SignIn;

public sealed record AdminLogin(string? Email, string? Password);

public sealed record MfaChallenge(string MfaToken);

public sealed record MfaVerify(string? MfaToken, string? Code);

public sealed record AdminSession(Guid UserId, string FullName, string Role, IReadOnlyList<string> Permissions, string CsrfToken);

/// <summary>adminLogin, adminMfa, getAdminSession and adminLogout. Five failures, password or code, lock for 15 minutes.</summary>
public static class AdminEndpoints
{
    private const string MfaAudience = "tayy-mfa";
    private const int MaxFailures = 5;
    private static readonly TimeSpan LockFor = TimeSpan.FromMinutes(15);
    private static readonly TimeSpan MfaLifetime = TimeSpan.FromMinutes(5);
    private static readonly JsonWebTokenHandler Jwt = new() { SetDefaultTimesOnTokenCreation = false };

    private sealed record Account(Guid Id, string FullName, string Role, string SecretHash, byte[]? TotpSecret, DateTime? LockedUntil);

    public static RouteGroupBuilder MapAdminSignIn(this RouteGroupBuilder auth)
    {
        auth.MapPost("/admin", Login).WithName("adminLogin").RequireRateLimiting(CodeEndpoints.RateLimit);
        auth.MapPost("/admin/mfa", Mfa).WithName("adminMfa").RequireRateLimiting(CodeEndpoints.RateLimit);
        auth.MapGet("/admin/session", GetSession).WithName("getAdminSession").RequireAuthorization(AdminAuth.Policy);
        auth.MapDelete("/admin/session", Logout).WithName("adminLogout").RequireAuthorization(AdminAuth.Policy);
        return auth;
    }

    private static async Task<Results<Ok<MfaChallenge>, ProblemHttpResult>> Login(
        AdminLogin body, TayyDb db, TimeProvider time, Auth.SigningKey key, IOptions<Auth.JwtOptions> jwt, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(body.Email) || string.IsNullOrEmpty(body.Password))
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong",
                new Dictionary<string, string[]> { ["email"] = ["required"], ["password"] = ["required"] });
        }

        var now = time.GetUtcNow();
        var account = await Find(db, u => u.Email == body.Email.Trim(), cancellationToken);
        if (account?.LockedUntil > now.UtcDateTime)
        {
            return Problems.Refuse(StatusCodes.Status403Forbidden, ErrorCodes.AccountLocked, "Locked for 15 minutes");
        }

        // Verify runs even for an unknown email, so the answer takes as long and says the same.
        if (!Passwords.Verify(body.Password, account?.SecretHash) || account?.TotpSecret is null)
        {
            if (account is not null)
            {
                await RecordFailure(db, account.Id, now, cancellationToken);
            }

            return Problems.Refuse(StatusCodes.Status401Unauthorized, ErrorCodes.CredentialsInvalid, "Wrong email or password");
        }

        var mfaToken = Jwt.CreateToken(new SecurityTokenDescriptor
        {
            Issuer = jwt.Value.Issuer,
            Audience = MfaAudience,
            Subject = new ClaimsIdentity([new Claim("sub", account.Id.ToString())]),
            IssuedAt = now.UtcDateTime,
            NotBefore = now.UtcDateTime,
            Expires = (now + MfaLifetime).UtcDateTime,
            SigningCredentials = new SigningCredentials(key.Key, SecurityAlgorithms.EcdsaSha256),
        });
        return TypedResults.Ok(new MfaChallenge(mfaToken));
    }

    private static async Task<Results<Ok<AdminSession>, ProblemHttpResult>> Mfa(
        MfaVerify body, HttpContext http, TayyDb db, AdminSessions sessions, TimeProvider time, IDataProtectionProvider protection,
        Auth.SigningKey key, IOptions<Auth.JwtOptions> jwt, CancellationToken cancellationToken)
    {
        if (string.IsNullOrEmpty(body.MfaToken) || string.IsNullOrEmpty(body.Code))
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong",
                new Dictionary<string, string[]> { ["mfaToken"] = ["required"], ["code"] = ["required"] });
        }

        var proof = await Jwt.ValidateTokenAsync(body.MfaToken, new TokenValidationParameters
        {
            ValidIssuer = jwt.Value.Issuer,
            ValidAudience = MfaAudience,
            IssuerSigningKey = key.Key,
            ValidAlgorithms = [SecurityAlgorithms.EcdsaSha256],
            ClockSkew = TimeSpan.FromSeconds(30),
        });
        var now = time.GetUtcNow();
        var account = proof.IsValid && proof.Claims.TryGetValue("sub", out var sub) && Guid.TryParse(sub as string, out var id)
            ? await Find(db, u => u.Id == id, cancellationToken)
            : null;
        if (account?.TotpSecret is null || account.LockedUntil > now.UtcDateTime)
        {
            return Problems.Refuse(StatusCodes.Status401Unauthorized, ErrorCodes.MfaInvalid, "Sign in again");
        }

        var secret = protection.TotpProtector().Unprotect(account.TotpSecret);
        if (!Totp.Verify(secret, body.Code, now))
        {
            await RecordFailure(db, account.Id, now, cancellationToken);
            return Problems.Refuse(StatusCodes.Status401Unauthorized, ErrorCodes.MfaInvalid, "Wrong code");
        }

        await db.Database.ExecuteSqlInterpolatedAsync($"""
            update credentials set failed_attempts = 0, totp_confirmed_at = coalesce(totp_confirmed_at, {now.UtcDateTime})
            where user_id = {account.Id}
            """, cancellationToken);
        var cookie = sessions.Start(account.Id, http.Request.Headers.UserAgent.ToString(), http.Connection.RemoteIpAddress, http.Response);
        await db.SaveChangesAsync(cancellationToken);

        return TypedResults.Ok(new AdminSession(account.Id, account.FullName, account.Role, Permissions.OfRole[account.Role], AdminAuth.CsrfFor(cookie)));
    }

    private static Ok<AdminSession> GetSession(ClaimsPrincipal user, HttpRequest request) => TypedResults.Ok(new AdminSession(
        Guid.Parse(user.FindFirstValue("sub")!),
        user.FindFirstValue("name")!,
        user.FindFirstValue("role")!,
        [.. user.FindAll("permission").Select(claim => claim.Value)],
        AdminAuth.CsrfFor(request.Cookies[AdminAuth.Cookie]!)));

    private static async Task<NoContent> Logout(ClaimsPrincipal user, HttpResponse response, AdminSessions sessions, CancellationToken cancellationToken)
    {
        await sessions.EndAsync(Guid.Parse(user.FindFirstValue("sid")!), response, cancellationToken);
        return TypedResults.NoContent();
    }

    private static Task<Account?> Find(TayyDb db, System.Linq.Expressions.Expression<Func<Infrastructure.Database.Entities.User, bool>> which,
        CancellationToken cancellationToken) =>
        db.Users.AsNoTracking()
            .Where(u => u.Kind == "admin" && u.Status == "active")
            .Where(which)
            .Join(db.Credentials, u => u.Id, c => c.UserId, (u, c) => new { u, c })
            .Join(db.AdminRoles, x => x.u.Id, r => r.UserId, (x, r) =>
                new Account(x.u.Id, x.u.FullName, r.Role, x.c.SecretHash, x.c.TotpSecret, x.c.LockedUntil))
            .SingleOrDefaultAsync(cancellationToken);

    // One guarded statement: the fifth failure locks the account for 15 minutes and starts the count again.
    private static Task RecordFailure(TayyDb db, Guid userId, DateTimeOffset now, CancellationToken cancellationToken) =>
        db.Database.ExecuteSqlInterpolatedAsync($"""
            update credentials set
              locked_until = case when failed_attempts + 1 >= {MaxFailures} then {(now + LockFor).UtcDateTime} else locked_until end,
              failed_attempts = case when failed_attempts + 1 >= {MaxFailures} then 0 else failed_attempts + 1 end,
              updated_at = {now.UtcDateTime}
            where user_id = {userId}
            """, cancellationToken);
}
