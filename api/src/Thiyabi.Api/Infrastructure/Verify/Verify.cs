using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Options;

namespace Thiyabi.Api.Infrastructure.Verify;

/// <summary>
/// Sign-in codes go out by WhatsApp, and by SMS only when WhatsApp fails (docs/08-launch.md). ChinqIT Verify
/// creates and checks the code; on your computer and in tests a fixed code stands in. Changing provider means
/// writing another <see cref="ICodeSender"/>, nothing else.
/// </summary>
public static class Verify
{
    public const string WhatsApp = "whatsapp";
    public const string Sms = "sms";

    public sealed class VerifyOptions
    {
        /// <summary>"chinqit", or "fixed" on your computer and in tests (never in production).</summary>
        public string Mode { get; set; } = "chinqit";

        public string FixedCode { get; set; } = "0000";

        public string ApiKey { get; set; } = "";

        public Uri BaseUrl { get; set; } = new("https://sms.chinqit.com/api/v2/");

        /// <summary>The app draws as many boxes as this says. Your designs have 4; 6 is harder to guess.</summary>
        public int CodeLength { get; set; } = 4;

        /// <summary>Try SMS when WhatsApp fails and the app did not ask for a channel.</summary>
        public bool SmsFallback { get; set; } = true;
    }

    public static IServiceCollection AddVerify(this IServiceCollection services, IConfiguration configuration, IHostEnvironment environment)
    {
        var section = configuration.GetSection("Verify");
        services.Configure<VerifyOptions>(section);
        var mode = section.GetValue<string>("Mode") ?? "chinqit";

        if (mode == "fixed")
        {
            if (environment.IsProduction())
            {
                throw new InvalidOperationException("Verify:Mode 'fixed' signs anyone in with one code. Never in production.");
            }

            services.AddSingleton<ICodeSender, FixedCodeSender>();
        }
        else
        {
            services.AddHttpClient<ICodeSender, ChinqitCodeSender>((provider, http) =>
            {
                var options = provider.GetRequiredService<IOptions<VerifyOptions>>().Value;
                http.BaseAddress = options.BaseUrl;
                http.Timeout = TimeSpan.FromSeconds(15);
                http.DefaultRequestHeaders.Add("X-API-Key", options.ApiKey);
            });
        }

        return services;
    }
}

public enum CodeCheck
{
    Verified,
    Invalid,
    Expired,
    Exhausted,
}

/// <summary>The provider could not send the code on that channel.</summary>
public sealed class CodeNotSentException(string message) : Exception(message);

public interface ICodeSender
{
    /// <returns>The provider's message id, if it gives one.</returns>
    Task<string?> SendAsync(Guid challengeId, string phone, string channel, int codeLength, TimeSpan expiresIn, int maxAttempts,
        string language, string? smsHash, CancellationToken cancellationToken);

    Task<CodeCheck> CheckAsync(string phone, string channel, string code, CancellationToken cancellationToken);
}

internal sealed class FixedCodeSender(IOptions<Verify.VerifyOptions> options) : ICodeSender
{
    public Task<string?> SendAsync(Guid challengeId, string phone, string channel, int codeLength, TimeSpan expiresIn, int maxAttempts,
        string language, string? smsHash, CancellationToken cancellationToken) => Task.FromResult<string?>(null);

    public Task<CodeCheck> CheckAsync(string phone, string channel, string code, CancellationToken cancellationToken) =>
        Task.FromResult(code == options.Value.FixedCode ? CodeCheck.Verified : CodeCheck.Invalid);
}

/// <summary>ChinqIT Verify API v2: POST /code sends, POST /check checks by phone and channel.</summary>
internal sealed class ChinqitCodeSender(HttpClient http, ILogger<ChinqitCodeSender> logger) : ICodeSender
{
    public async Task<string?> SendAsync(Guid challengeId, string phone, string channel, int codeLength, TimeSpan expiresIn, int maxAttempts,
        string language, string? smsHash, CancellationToken cancellationToken)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, "code")
        {
            Content = JsonContent.Create(new Dictionary<string, object?>
            {
                ["phoneNumber"] = phone,
                ["channel"] = channel,
                ["codeLength"] = codeLength,
                ["expiresIn"] = (int)expiresIn.TotalSeconds,
                ["maxAttempts"] = maxAttempts,
                ["language"] = language,
                ["hash"] = channel == Verify.Sms ? smsHash : null,
            }),
        };
        request.Headers.Add("Idempotency-Key", $"{challengeId}-{channel}"); // a retry of this send, not a new code

        using var response = await http.SendAsync(request, cancellationToken);
        var body = await Body(response, cancellationToken);
        if (!response.IsSuccessStatusCode)
        {
            // The phone number is never logged; the provider's code and the status say enough.
            logger.LogWarning("ChinqIT did not send a code by {Channel}: {Status} {Code}", channel, (int)response.StatusCode, ErrorCode(body));
            throw new CodeNotSentException($"ChinqIT answered {(int)response.StatusCode} {ErrorCode(body)}");
        }

        return body.TryGetProperty("messageId", out var id) ? id.GetString() : null;
    }

    public async Task<CodeCheck> CheckAsync(string phone, string channel, string code, CancellationToken cancellationToken)
    {
        using var response = await http.PostAsJsonAsync("check",
            new Dictionary<string, string> { ["phoneNumber"] = phone, ["otp"] = code, ["channel"] = channel }, cancellationToken);
        var body = await Body(response, cancellationToken);

        if (response.IsSuccessStatusCode && body.TryGetProperty("verified", out var verified) && verified.GetBoolean())
        {
            return CodeCheck.Verified;
        }

        return (response.StatusCode, ErrorCode(body)) switch
        {
            (HttpStatusCode.BadRequest, "OTP_INVALID" or "VALIDATION_FAILED") => CodeCheck.Invalid,
            (HttpStatusCode.BadRequest, "OTP_ATTEMPTS_EXHAUSTED") => CodeCheck.Exhausted,
            (HttpStatusCode.NotFound, "OTP_NOT_FOUND") => CodeCheck.Expired,
            (HttpStatusCode.TooManyRequests, "OTP_VERIFY_LOCKED") => CodeCheck.Exhausted,
            var (status, error) => throw new HttpRequestException($"ChinqIT check answered {(int)status} {error}"),
        };
    }

    private static async Task<JsonElement> Body(HttpResponseMessage response, CancellationToken cancellationToken)
    {
        try
        {
            return await response.Content.ReadFromJsonAsync<JsonElement>(cancellationToken);
        }
        catch (JsonException)
        {
            return default;
        }
    }

    private static string? ErrorCode(JsonElement body) =>
        body.ValueKind == JsonValueKind.Object && body.TryGetProperty("code", out var code) ? code.GetString() : null;
}
