using System.Buffers.Text;
using System.Net;
using System.Security.Claims;
using System.Security.Cryptography;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;

namespace Thiyabi.Api.Infrastructure.Auth;

/// <summary>Sent at sign-in so a session can be recognised later (contract: Device).</summary>
public sealed record DeviceInfo(string Name, string Platform, string AppVersion);

/// <summary>Contract: Tokens. The app keeps both in secure storage.</summary>
public sealed record Tokens(string AccessToken, int ExpiresInSeconds, string RefreshToken);

/// <summary>
/// One session per signed-in device. The access token lasts 15 minutes; the refresh token lasts 60 days and is
/// stored only as its SHA-256, so a copy of the database cannot sign anyone in.
/// </summary>
public sealed class Sessions(ThiyabiDb db, TimeProvider time, Auth.SigningKey key, IOptions<Auth.JwtOptions> options)
{
    public static readonly TimeSpan AccessLifetime = TimeSpan.FromMinutes(15);
    public static readonly TimeSpan RefreshLifetime = TimeSpan.FromDays(60);

    private static readonly JsonWebTokenHandler Writer = new() { SetDefaultTimesOnTokenCreation = false };

    public enum Renewal
    {
        Renewed,
        Unknown,
        Reused,
    }

    /// <summary>Adds the session to the context; the caller saves it in its own transaction.</summary>
    public Tokens Start(Guid userId, string app, DeviceInfo device, IPAddress? ip) =>
        Open(userId, app, $"{device.Name} · {device.Platform} · {device.AppVersion}", ip, time.GetUtcNow()).Tokens;

    /// <summary>
    /// A refresh token works once: it opens a new session and links the old one to it. Seeing a used token again means
    /// it was copied, so every session that followed it on that device ends (docs/03-api.md, "Renewal").
    /// </summary>
    public async Task<(Renewal Result, Tokens? Tokens)> RenewAsync(string refreshToken, IPAddress? ip, CancellationToken cancellationToken)
    {
        var hash = HashOf(refreshToken);
        var now = time.GetUtcNow();
        var old = hash is null ? null : await db.Sessions.AsNoTracking().SingleOrDefaultAsync(s => s.RefreshTokenHash == hash, cancellationToken);
        if (old is null)
        {
            return (Renewal.Unknown, null);
        }

        if (old.ReplacedBy is not null)
        {
            await EndChainAsync(old.Id, cancellationToken);
            return (Renewal.Reused, null);
        }

        if (old.RevokedAt is not null || old.ExpiresAt <= now.UtcDateTime)
        {
            return (Renewal.Unknown, null);
        }

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var (next, tokens) = Open(old.UserId, old.App, old.DeviceName, ip, now);
        await db.SaveChangesAsync(cancellationToken);

        // One guarded statement: of two renewals with the same token, only one links the old session.
        var linked = await db.Database.ExecuteSqlInterpolatedAsync($"""
            update sessions set replaced_by = {next.Id}, last_used_at = {now.UtcDateTime}
            where id = {old.Id} and replaced_by is null and revoked_at is null
            """, cancellationToken) == 1;
        if (!linked)
        {
            await transaction.RollbackAsync(cancellationToken);
            db.ChangeTracker.Clear();
            await EndChainAsync(old.Id, cancellationToken);
            return (Renewal.Reused, null);
        }

        await transaction.CommitAsync(cancellationToken);
        return (Renewal.Renewed, tokens);
    }

    /// <summary>Sign out: the session ends, and with it its access token at the next request.</summary>
    public Task EndAsync(Guid sessionId, CancellationToken cancellationToken) =>
        db.Database.ExecuteSqlInterpolatedAsync(
            $"update sessions set revoked_at = {time.GetUtcNow().UtcDateTime} where id = {sessionId} and revoked_at is null", cancellationToken);

    /// <summary>Checked on every request, so a signed-out device loses access at once, not 15 minutes later.</summary>
    public Task<bool> IsLiveAsync(Guid sessionId, CancellationToken cancellationToken) =>
        db.Sessions.AnyAsync(s => s.Id == sessionId && s.RevokedAt == null, cancellationToken);

    /// <summary>A driver or a laundry still uses the PIN that was handed over.</summary>
    public Task<bool> MustChangePinAsync(Guid userId, CancellationToken cancellationToken) =>
        db.Credentials.AnyAsync(c => c.UserId == userId && c.MustChange, cancellationToken);

    /// <summary>Signs a person out everywhere.</summary>
    public static Task EndAllAsync(ThiyabiDb db, Guid userId, DateTimeOffset now, CancellationToken cancellationToken) =>
        db.Database.ExecuteSqlInterpolatedAsync(
            $"update sessions set revoked_at = {now.UtcDateTime} where user_id = {userId} and revoked_at is null", cancellationToken);

    private Task EndChainAsync(Guid from, CancellationToken cancellationToken) =>
        db.Database.ExecuteSqlInterpolatedAsync($"""
            with recursive chain as (
              select id, replaced_by from sessions where id = {from}
              union all
              select s.id, s.replaced_by from sessions s join chain c on s.id = c.replaced_by)
            update sessions set revoked_at = {time.GetUtcNow().UtcDateTime}
            where id in (select id from chain) and revoked_at is null
            """, cancellationToken);

    private (Session Session, Tokens Tokens) Open(Guid userId, string app, string? deviceName, IPAddress? ip, DateTimeOffset now)
    {
        var refreshToken = RandomNumberGenerator.GetBytes(32);
        var session = new Session
        {
            Id = Guid.CreateVersion7(now),
            UserId = userId,
            App = app,
            RefreshTokenHash = SHA256.HashData(refreshToken),
            DeviceName = deviceName,
            Ip = ip,
            CreatedAt = now.UtcDateTime,
            LastUsedAt = now.UtcDateTime,
            ExpiresAt = (now + RefreshLifetime).UtcDateTime,
        };
        db.Sessions.Add(session);

        var tokens = new Tokens(AccessToken(userId, app, session.Id, now), (int)AccessLifetime.TotalSeconds, Base64Url.EncodeToString(refreshToken));
        return (session, tokens);
    }

    private static byte[]? HashOf(string refreshToken)
    {
        var bytes = new byte[32];
        return Base64Url.TryDecodeFromChars(refreshToken, bytes, out var written) && written == 32 ? SHA256.HashData(bytes) : null;
    }

    private string AccessToken(Guid userId, string app, Guid sessionId, DateTimeOffset now) => Writer.CreateToken(new SecurityTokenDescriptor
    {
        Issuer = options.Value.Issuer,
        Subject = new ClaimsIdentity([
            new Claim("sub", userId.ToString()),
            new Claim("app", app),
            new Claim("sid", sessionId.ToString()),
        ]),
        IssuedAt = now.UtcDateTime,
        NotBefore = now.UtcDateTime,
        Expires = (now + AccessLifetime).UtcDateTime,
        SigningCredentials = new SigningCredentials(key.Key, SecurityAlgorithms.EcdsaSha256),
    });

    /// <summary>The signed-in user of a request that passed an app policy.</summary>
    public static Guid UserId(ClaimsPrincipal user) => Guid.Parse(user.FindFirstValue("sub")!);
}
