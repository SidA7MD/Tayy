using System.Collections.Concurrent;
using System.Globalization;
using System.Net.Http.Headers;
using System.Text.Json;
using Microsoft.Extensions.Options;

namespace Thiyabi.Api.Infrastructure.Bankily;

/// <summary>
/// Paying inside the app with B-PAY (docs/03-api.md, "Paying with Bankily in the app"). Off until BPM has given the access;
/// on your computer and in tests a stand-in answers. Another wallet means another <see cref="IBankily"/>, nothing else.
/// </summary>
public static class BankilySetup
{
    public sealed class BankilyOptions
    {
        /// <summary>"off", "bpay", or "fake" on your computer and in tests (never in production).</summary>
        public string Mode { get; set; } = "off";

        public Uri? BaseUrl { get; set; }

        public string Username { get; set; } = "";

        public string Password { get; set; } = "";
    }

    public static IServiceCollection AddBankily(this IServiceCollection services, IConfiguration configuration, IHostEnvironment environment)
    {
        var section = configuration.GetSection("Bankily");
        services.Configure<BankilyOptions>(section);
        switch (section.GetValue<string>("Mode") ?? "off")
        {
            case "off":
                services.AddSingleton<IBankily, NoBankily>();
                break;
            case "fake" when environment.IsProduction():
                throw new InvalidOperationException("Bankily:Mode 'fake' says yes without any money. Never in production.");
            case "fake":
                services.AddSingleton<IBankily, FakeBankily>();
                break;
            case "bpay":
                if (section.GetValue<Uri>("BaseUrl") is null)
                {
                    throw new InvalidOperationException("Bankily:BaseUrl is missing.");
                }

                services.AddHttpClient<IBankily, BpayBankily>((provider, http) =>
                {
                    http.BaseAddress = provider.GetRequiredService<IOptions<BankilyOptions>>().Value.BaseUrl;
                    http.Timeout = TimeSpan.FromSeconds(45);
                });
                break;
            case var mode:
                throw new InvalidOperationException($"Bankily:Mode '{mode}' is unknown.");
        }

        return services;
    }
}

public enum BankilyOutcome
{
    /// <summary>No answer, or one that says neither yes nor no. The money may have moved: never ask for it again.</summary>
    Unclear,
    Paid,
    Refused,
}

public sealed record BankilyAnswer(BankilyOutcome Outcome, string? TransactionId = null, string? ErrorCode = null);

/// <summary>Nothing was asked of Bankily, so nothing can have been paid.</summary>
public sealed class BankilyDownException(string message, Exception? inner = null) : Exception(message, inner);

public interface IBankily
{
    /// <summary>False until the access is set: nobody can turn the setting on.</summary>
    bool IsConfigured { get; }

    /// <summary>Asks for the money once. The passcode goes to Bankily and nowhere else.</summary>
    Task<BankilyAnswer> PayAsync(string operationId, string payerPhone, string passcode, int amount, string language, CancellationToken cancellationToken);

    /// <summary>What became of a payment that stayed unclear.</summary>
    Task<BankilyAnswer> CheckAsync(string operationId, CancellationToken cancellationToken);
}

internal sealed class NoBankily : IBankily
{
    public bool IsConfigured => false;

    public Task<BankilyAnswer> PayAsync(string operationId, string payerPhone, string passcode, int amount, string language, CancellationToken cancellationToken) =>
        throw new BankilyDownException("Bankily is off.");

    public Task<BankilyAnswer> CheckAsync(string operationId, CancellationToken cancellationToken) =>
        Task.FromResult(new BankilyAnswer(BankilyOutcome.Unclear));
}

/// <summary>Passcode 0000 is refused, 9999 stays unclear until the worker asks again, 5555 finds Bankily down, any other pays.</summary>
internal sealed class FakeBankily : IBankily
{
    private readonly ConcurrentDictionary<string, string> _transactions = new();

    public bool IsConfigured => true;

    public Task<BankilyAnswer> PayAsync(string operationId, string payerPhone, string passcode, int amount, string language, CancellationToken cancellationToken) =>
        passcode switch
        {
            "0000" => Task.FromResult(new BankilyAnswer(BankilyOutcome.Refused, ErrorCode: "refused")),
            "9999" => Task.FromResult(new BankilyAnswer(BankilyOutcome.Unclear)),
            "5555" => throw new BankilyDownException("The stand-in plays dead."),
            _ => CheckAsync(operationId, cancellationToken),
        };

    public Task<BankilyAnswer> CheckAsync(string operationId, CancellationToken cancellationToken) =>
        Task.FromResult(new BankilyAnswer(BankilyOutcome.Paid, _transactions.GetOrAdd(operationId, _ => "TEST" + Guid.NewGuid().ToString("N")[..12].ToUpperInvariant())));
}

/// <summary>
/// B-PAY as a public Mauritanian project describes it, not BPM: compare every name below with the specification that BPM gives
/// you before the first real payment. An answer that is not understood counts as unclear, never as a refusal.
/// </summary>
internal sealed class BpayBankily(HttpClient http, IOptions<BankilySetup.BankilyOptions> options, ILogger<BpayBankily> logger) : IBankily
{
    public bool IsConfigured => true;

    public async Task<BankilyAnswer> PayAsync(
        string operationId, string payerPhone, string passcode, int amount, string language, CancellationToken cancellationToken)
    {
        var token = await SignInAsync(cancellationToken);
        var body = new Dictionary<string, string>
        {
            ["clientPhone"] = payerPhone["+222".Length..],
            ["passcode"] = passcode,
            ["operationId"] = operationId,
            ["amount"] = amount.ToString(CultureInfo.InvariantCulture),
            ["language"] = language == "fr" ? "FR" : "AR",
        };
        if (await SendAsync("payment", body, token, cancellationToken) is not { } answer)
        {
            return new BankilyAnswer(BankilyOutcome.Unclear);
        }

        var code = Text(answer, "errorCode");
        return code switch
        {
            "0" => new BankilyAnswer(BankilyOutcome.Paid, Text(answer, "transactionId")),
            "1" => new BankilyAnswer(BankilyOutcome.Refused, ErrorCode: "refused"),
            _ => new BankilyAnswer(BankilyOutcome.Unclear, ErrorCode: code),
        };
    }

    public async Task<BankilyAnswer> CheckAsync(string operationId, CancellationToken cancellationToken)
    {
        string token;
        try
        {
            token = await SignInAsync(cancellationToken);
        }
        catch (BankilyDownException)
        {
            return new BankilyAnswer(BankilyOutcome.Unclear);
        }

        if (await SendAsync("checkTransaction", new() { ["operationId"] = operationId }, token, cancellationToken) is not { } answer)
        {
            return new BankilyAnswer(BankilyOutcome.Unclear);
        }

        return Text(answer, "status") switch
        {
            "TS" => new BankilyAnswer(BankilyOutcome.Paid, Text(answer, "transactionId")),
            "TF" => new BankilyAnswer(BankilyOutcome.Refused, ErrorCode: "refused"),
            var other => new BankilyAnswer(BankilyOutcome.Unclear, ErrorCode: other),
        };
    }

    private async Task<string> SignInAsync(CancellationToken cancellationToken)
    {
        try
        {
            using var form = new FormUrlEncodedContent(new Dictionary<string, string>
            {
                ["grant_type"] = "password",
                ["client_id"] = "ebankily",
                ["username"] = options.Value.Username,
                ["password"] = options.Value.Password,
            });
            using var response = await http.PostAsync("authentication", form, cancellationToken);
            response.EnsureSuccessStatusCode();
            return Text(await response.Content.ReadFromJsonAsync<JsonElement>(cancellationToken), "access_token")
                ?? throw new BankilyDownException("Bankily gave no token.");
        }
        catch (Exception e) when (e is HttpRequestException or OperationCanceledException or JsonException)
        {
            throw new BankilyDownException("Bankily did not let us in.", e);
        }
    }

    /// <summary>Null when there is no readable answer. Nothing of the request is logged: it holds the passcode and the phone.</summary>
    private async Task<JsonElement?> SendAsync(string path, Dictionary<string, string> body, string token, CancellationToken cancellationToken)
    {
        try
        {
            using var request = new HttpRequestMessage(HttpMethod.Post, path) { Content = JsonContent.Create(body) };
            request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token);
            using var response = await http.SendAsync(request, cancellationToken);
            if (!response.IsSuccessStatusCode)
            {
                logger.LogWarning("Bankily answered {Status} to {Path}", (int)response.StatusCode, path);
                return null;
            }

            return await response.Content.ReadFromJsonAsync<JsonElement>(cancellationToken);
        }
        catch (Exception e) when (e is HttpRequestException or OperationCanceledException or JsonException)
        {
            logger.LogWarning("Bankily gave no answer to {Path}: {Error}", path, e.GetType().Name);
            return null;
        }
    }

    private static string? Text(JsonElement body, string name) =>
        body.ValueKind == JsonValueKind.Object && body.TryGetProperty(name, out var value)
            ? value.ValueKind == JsonValueKind.String ? value.GetString() : value.ToString()
            : null;
}
