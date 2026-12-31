using System.Buffers.Text;
using System.Net;
using System.Security.Claims;
using System.Security.Cryptography;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Infrastructure.Database.Entities;

namespace Tayy.Api.Infrastructure.Auth;

/// <summary>Sent at sign-in so a session can be recognised later (contract: Device).</summary>
public sealed record DeviceInfo(string Name, string Platform, string AppVersion);

/// <summary>Contract: Tokens. The app keeps both in secure storage.</summary>
public sealed record Tokens(string AccessToken, int ExpiresInSeconds, string RefreshToken);

/// <summary>
/// One session per signed-in device. The access token lasts 15 minutes; the refresh token lasts 60 days and is
/// stored only as its SHA-256, so a copy of the database cannot sign anyone in.
/// </summary>
public sealed class Sessions(TayyDb db, TimeProvider time, Auth.SigningKey key, IOptions<Auth.JwtOptions> options)
{
    public static readonly TimeSpan AccessLifetime = TimeSpan.FromMinutes(15);
    public static readonly TimeSpan RefreshLifetime = TimeSpan.FromDays(60);

    private static readonly JsonWebTokenHandler Writer = new() { SetDefaultTimesOnTokenCreation = false };

    /// <summary>Adds the session to the context; the caller saves it in its own transaction.</summary>
    public Tokens Start(Guid userId, string app, DeviceInfo device, IPAddress? ip)
    {
        var now = time.GetUtcNow();
        var refreshToken = RandomNumberGenerator.GetBytes(32);
        var session = new Session
        {
            Id = Guid.CreateVersion7(now),
            UserId = userId,
            App = app,
            RefreshTokenHash = SHA256.HashData(refreshToken),
            DeviceName = $"{device.Name} · {device.Platform} · {device.AppVersion}",
            Ip = ip,
            CreatedAt = now.UtcDateTime,
            LastUsedAt = now.UtcDateTime,
            ExpiresAt = (now + RefreshLifetime).UtcDateTime,
        };
        db.Sessions.Add(session);

        return new Tokens(AccessToken(userId, app, session.Id, now), (int)AccessLifetime.TotalSeconds, Base64Url.EncodeToString(refreshToken));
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
