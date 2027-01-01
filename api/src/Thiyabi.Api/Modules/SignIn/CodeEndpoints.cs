using System.Security.Claims;
using System.Text.RegularExpressions;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using Npgsql;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Verify;

namespace Thiyabi.Api.Modules.SignIn;

public sealed record OtpRequest(string? Phone, string? Purpose, string? Channel, string? SmsHash);

public sealed record OtpChallengeResult(Guid ChallengeId, int CodeLength, string Channel, int ResendAfterSeconds, int ExpiresInSeconds);

public sealed record OtpVerify(Guid? ChallengeId, string? Code, DeviceInfo? Device);

public sealed record OtpResult(string Outcome, Tokens? Tokens, string? SignupToken);

public sealed record Signup(string? SignupToken, string? FullName, Guid? ZoneId, string? AcceptedTermsVersion, string? Locale, DeviceInfo? Device);

/// <summary>
/// requestOtp, verifyOtp and signUp (docs/03-api.md, "Sign-in and permissions"). A phone gets 3 codes in 15 minutes
/// and 10 a day, an address 20 an hour, a code 5 tries. Asking for a code never tells whether the phone has an account.
/// </summary>
public static partial class CodeEndpoints
{
    public const string RateLimit = "sign-in";
    private const string SignupAudience = "thiyabi-signup";

    private static readonly TimeSpan CodeLifetime = TimeSpan.FromMinutes(5);
    private static readonly TimeSpan ResendAfter = TimeSpan.FromSeconds(30);
    private static readonly TimeSpan SignupLifetime = TimeSpan.FromMinutes(15);
    private const int MaxAttempts = 5;
    private static readonly JsonWebTokenHandler Jwt = new() { SetDefaultTimesOnTokenCreation = false };

    public static IServiceCollection AddSignInLimits(this IServiceCollection services) => services.AddRateLimiter(options =>
    {
        options.RejectionStatusCode = StatusCodes.Status429TooManyRequests; // becomes a rate_limited problem
        options.AddPolicy(RateLimit, context => RateLimitPartition.GetFixedWindowLimiter(
            context.Connection.RemoteIpAddress?.ToString() ?? "unknown",
            _ => new FixedWindowRateLimiterOptions { PermitLimit = 60, Window = TimeSpan.FromMinutes(1) }));
    });

    public static RouteGroupBuilder MapSignInCodes(this RouteGroupBuilder auth)
    {
        auth.MapPost("/otp", RequestOtp).WithName("requestOtp").RequireRateLimiting(RateLimit);
        auth.MapPost("/otp/verify", VerifyOtp).WithName("verifyOtp").RequireRateLimiting(RateLimit);
        auth.MapPost("/signup", SignUp).WithName("signUp").RequireRateLimiting(RateLimit);
        return auth;
    }

    private static async Task<Results<Ok<OtpChallengeResult>, ProblemHttpResult>> RequestOtp(
        OtpRequest body, HttpContext http, ThiyabiDb db, ICodeSender sender, TimeProvider time, IOptions<Verify.VerifyOptions> verify,
        CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        if (body.Phone is null || !Phone().IsMatch(body.Phone)) errors["phone"] = ["mauritanian_phone"];
        if (body.Purpose is not ("login" or "signup")) errors["purpose"] = ["one_of:login,signup"];
        if (body.Channel is not (null or Verify.WhatsApp or Verify.Sms)) errors["channel"] = ["one_of:whatsapp,sms"];
        if (body.SmsHash is { Length: not 11 }) errors["smsHash"] = ["length:11"];
        if (errors.Count > 0) return Invalid(errors);
        var phone = body.Phone!;

        if (await db.Users.AnyAsync(u => u.Kind == "customer" && u.Phone == phone && u.Status == "blocked", cancellationToken))
        {
            return Problems.Refuse(StatusCodes.Status403Forbidden, ErrorCodes.PhoneBlocked, "Phone blocked");
        }

        var now = time.GetUtcNow();
        var ip = http.Connection.RemoteIpAddress;
        var challenge = new OtpChallenge
        {
            Id = Guid.CreateVersion7(now),
            Phone = phone,
            Purpose = body.Purpose!,
            Channel = body.Channel ?? Verify.WhatsApp,
            CodeLength = verify.Value.CodeLength,
            MaxAttempts = MaxAttempts,
            ResendAfter = (now + ResendAfter).UtcDateTime,
            ExpiresAt = (now + CodeLifetime).UtcDateTime,
            Ip = ip,
            CreatedAt = now.UtcDateTime,
        };

        // Count and insert under a lock on the phone, so two requests at once cannot both slip under a limit.
        await using (var transaction = await db.Database.BeginTransactionAsync(cancellationToken))
        {
            await db.Database.ExecuteSqlInterpolatedAsync($"select pg_advisory_xact_lock(hashtextextended({phone}, 0))", cancellationToken);
            var at = now.UtcDateTime;
            var recent = db.OtpChallenges.Where(c => c.Phone == phone);
            var limited =
                await recent.CountAsync(c => c.CreatedAt > at.AddMinutes(-15), cancellationToken) >= 3
                || await recent.CountAsync(c => c.CreatedAt > at.AddDays(-1), cancellationToken) >= 10
                || await recent.AnyAsync(c => c.ResendAfter > at && c.ConsumedAt == null, cancellationToken)
                || (ip is not null && await db.OtpChallenges.CountAsync(c => c.Ip == ip && c.CreatedAt > at.AddHours(-1), cancellationToken) >= 20);
            if (limited)
            {
                return Problems.Refuse(StatusCodes.Status429TooManyRequests, ErrorCodes.RateLimited, "Too many codes");
            }

            db.OtpChallenges.Add(challenge);
            await db.SaveChangesAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);
        }

        var language = http.Request.Headers.AcceptLanguage.ToString().StartsWith("fr", StringComparison.OrdinalIgnoreCase) ? "fr" : "ar";
        try
        {
            challenge.ProviderMessageId = await Send(challenge.Channel);
        }
        catch (CodeNotSentException) when (challenge.Channel == Verify.WhatsApp && body.Channel is null && verify.Value.SmsFallback)
        {
            challenge.Channel = Verify.Sms;
            challenge.ProviderMessageId = await Send(challenge.Channel);
        }

        await db.SaveChangesAsync(CancellationToken.None);
        return TypedResults.Ok(new OtpChallengeResult(
            challenge.Id, challenge.CodeLength, challenge.Channel, (int)ResendAfter.TotalSeconds, (int)CodeLifetime.TotalSeconds));

        Task<string?> Send(string channel) => sender.SendAsync(challenge.Id, phone, channel, challenge.CodeLength, CodeLifetime,
            MaxAttempts, language, body.SmsHash, cancellationToken);
    }

    private static async Task<Results<Ok<OtpResult>, ProblemHttpResult>> VerifyOtp(
        OtpVerify body, HttpContext http, ThiyabiDb db, ICodeSender sender, Sessions sessions, TimeProvider time,
        Auth.SigningKey key, IOptions<Auth.JwtOptions> jwt, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        if (body.ChallengeId is null) errors["challengeId"] = ["required"];
        if (body.Code is null || !Code().IsMatch(body.Code)) errors["code"] = ["digits:4-8"];
        AddDeviceErrors(body.Device, errors);
        if (errors.Count > 0) return Invalid(errors);

        var now = time.GetUtcNow().UtcDateTime;
        var id = body.ChallengeId!.Value;

        // One guarded statement spends a try; nothing is read first.
        var spent = await db.Database.ExecuteSqlInterpolatedAsync($"""
            update otp_challenges set attempts = attempts + 1
            where id = {id} and consumed_at is null and expires_at > {now} and attempts < max_attempts
            """, cancellationToken) == 1;
        var challenge = await db.OtpChallenges.AsNoTracking().SingleOrDefaultAsync(c => c.Id == id, cancellationToken);
        if (!spent || challenge is null)
        {
            return challenge is { ConsumedAt: null } && challenge.ExpiresAt > now
                ? Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.OtpAttemptsExhausted, "No tries left")
                : Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.OtpExpired, "Code expired");
        }

        switch (await sender.CheckAsync(challenge.Phone, challenge.Channel, body.Code!, cancellationToken))
        {
            case CodeCheck.Invalid:
                return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.OtpInvalid, "Wrong code");
            case CodeCheck.Expired:
                return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.OtpExpired, "Code expired");
            case CodeCheck.Exhausted:
                return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.OtpAttemptsExhausted, "No tries left");
        }

        var consumed = await db.Database.ExecuteSqlInterpolatedAsync(
            $"update otp_challenges set consumed_at = {now} where id = {id} and consumed_at is null", cancellationToken) == 1;
        if (!consumed)
        {
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.OtpExpired, "Code already used");
        }

        var customer = await db.Users.AsNoTracking()
            .Where(u => u.Kind == "customer" && u.Phone == challenge.Phone && u.Status != "deleted")
            .Select(u => new { u.Id, u.Status, SignedUp = db.CustomerProfiles.Any(p => p.UserId == u.Id) })
            .SingleOrDefaultAsync(cancellationToken);
        if (customer is { Status: "blocked" })
        {
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.OtpInvalid, "Phone blocked");
        }

        // Someone who only ordered by phone has not accepted the terms yet: they sign up, and find their orders.
        if (customer is { SignedUp: true })
        {
            var tokens = sessions.Start(customer.Id, Auth.Apps.Customer, body.Device!, http.Connection.RemoteIpAddress);
            await db.SaveChangesAsync(cancellationToken);
            return TypedResults.Ok(new OtpResult("signed_in", tokens, null));
        }

        var signupToken = Jwt.CreateToken(new SecurityTokenDescriptor
        {
            Issuer = jwt.Value.Issuer,
            Audience = SignupAudience,
            Subject = new ClaimsIdentity([new Claim("phone", challenge.Phone), new Claim("jti", id.ToString())]),
            IssuedAt = now,
            NotBefore = now,
            Expires = now + SignupLifetime,
            SigningCredentials = new SigningCredentials(key.Key, SecurityAlgorithms.EcdsaSha256),
        });
        return TypedResults.Ok(new OtpResult("signup_required", null, signupToken));
    }

    private static async Task<Results<Created<Tokens>, ProblemHttpResult>> SignUp(
        Signup body, HttpContext http, ThiyabiDb db, Sessions sessions, TimeProvider time, IConfiguration configuration,
        Auth.SigningKey key, IOptions<Auth.JwtOptions> jwt, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        var fullName = body.FullName?.Trim();
        if (string.IsNullOrEmpty(fullName) || fullName.Length > 120) errors["fullName"] = ["length:1-120"];
        if (body.Locale is not ("ar" or "fr")) errors["locale"] = ["one_of:ar,fr"];
        if (body.ZoneId is not { } zoneId || !await db.Zones.AnyAsync(z => z.Id == zoneId, cancellationToken)) errors["zoneId"] = ["unknown"];
        if (string.IsNullOrEmpty(body.SignupToken)) errors["signupToken"] = ["required"];
        if (string.IsNullOrEmpty(body.AcceptedTermsVersion)) errors["acceptedTermsVersion"] = ["required"];
        AddDeviceErrors(body.Device, errors);
        if (errors.Count > 0) return Invalid(errors);

        var proof = await Jwt.ValidateTokenAsync(body.SignupToken, new TokenValidationParameters
        {
            ValidIssuer = jwt.Value.Issuer,
            ValidAudience = SignupAudience,
            IssuerSigningKey = key.Key,
            ValidAlgorithms = [SecurityAlgorithms.EcdsaSha256],
            ClockSkew = TimeSpan.FromSeconds(30),
        });
        if (!proof.IsValid || !proof.Claims.TryGetValue("phone", out var claimed) || claimed is not string phone)
        {
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.SignupTokenInvalid, "Sign-up token invalid");
        }

        if (body.AcceptedTermsVersion != configuration["Terms:Version"])
        {
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.TermsOutdated, "Terms outdated");
        }

        var now = time.GetUtcNow();
        var user = await db.Users.SingleOrDefaultAsync(
            u => u.Kind == "customer" && u.Phone == phone && u.Status == "active" && !db.CustomerProfiles.Any(p => p.UserId == u.Id),
            cancellationToken);
        if (user is null)
        {
            user = new User { Id = Guid.CreateVersion7(now), Kind = "customer", Phone = phone, Status = "active", CreatedAt = now.UtcDateTime };
            db.Users.Add(user);
        }

        user.FullName = fullName!;
        user.Locale = body.Locale!;
        user.UpdatedAt = now.UtcDateTime;
        db.CustomerProfiles.Add(new CustomerProfile
        {
            UserId = user.Id,
            ZoneId = body.ZoneId,
            TermsVersion = body.AcceptedTermsVersion!,
            TermsAcceptedAt = now.UtcDateTime,
            PushOrders = true,
        });
        var tokens = sessions.Start(user.Id, Auth.Apps.Customer, body.Device!, http.Connection.RemoteIpAddress);

        try
        {
            await db.SaveChangesAsync(cancellationToken); // one transaction: account, profile and session
        }
        catch (DbUpdateException e) when (e.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
        {
            // The token was already used: this phone is a customer now.
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.SignupTokenInvalid, "Sign-up token already used");
        }

        return TypedResults.Created("/v1/customer/me", tokens);
    }

    internal static void AddDeviceErrors(DeviceInfo? device, Dictionary<string, string[]> errors)
    {
        if (device is null || string.IsNullOrWhiteSpace(device.Name) || string.IsNullOrWhiteSpace(device.AppVersion)
            || device.Platform is not ("android" or "ios" or "web"))
        {
            errors["device"] = ["name,platform,appVersion"];
        }
    }

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);

    [GeneratedRegex(@"^\+222[234][0-9]{7}$")]
    internal static partial Regex Phone();

    [GeneratedRegex(@"^[0-9]{4,8}$")]
    private static partial Regex Code();
}
