using System.Text.Json;
using System.Text.Json.Nodes;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Tayy.Api.Infrastructure.Database;

namespace Tayy.Api.Modules.Public;

/// <summary>Contract: PublicConfig. What an app needs before anyone signs in.</summary>
public sealed record PublicConfig(
    bool Maintenance,
    Name? MaintenanceMessage,
    JsonObject MinVersion,
    string SupportWhatsApp,
    string SupportHours,
    string TermsVersion,
    string TermsUrl,
    string PrivacyUrl,
    bool BankilyEnabled,
    int BookingDays);

/// <summary>
/// getPublicConfig. Each field is one row of app_settings, keyed by its contract name, holding a JSON value.
/// A missing row takes the starting value of docs/02-product.md, so a fresh database answers sensibly.
/// Changing a row changes what every app shows at its next start (task 1.12).
/// </summary>
public static class ConfigEndpoints
{
    public const int DefaultBookingDays = 4; // today and the next 3

    public static RouteGroupBuilder MapPublicConfig(this RouteGroupBuilder publicApi)
    {
        publicApi.MapGet("/config", GetPublicConfig).WithName("getPublicConfig");
        return publicApi;
    }

    private static async Task<Ok<PublicConfig>> GetPublicConfig(
        TayyDb db, IConfiguration configuration, HttpResponse response, CancellationToken cancellationToken)
    {
        var rows = await db.AppSettings.AsNoTracking().ToDictionaryAsync(s => s.Key, s => s.Value, cancellationToken);
        T Read<T>(string key, T otherwise) =>
            rows.TryGetValue(key, out var json) && JsonSerializer.Deserialize<T>(json, JsonSerializerOptions.Web) is { } value
                ? value
                : otherwise;

        var config = new PublicConfig(
            Maintenance: Read("maintenance", false),
            MaintenanceMessage: Read<Name?>("maintenanceMessage", null),
            MinVersion: Read("minVersion", new JsonObject()),
            SupportWhatsApp: Read("supportWhatsApp", configuration["Support:WhatsApp"] ?? "+22245000000"),
            SupportHours: Read("supportHours", "08:00-22:00"),
            TermsVersion: configuration["Terms:Version"] ?? "",
            TermsUrl: Read("termsUrl", "https://tayy.mr/terms"),
            PrivacyUrl: Read("privacyUrl", "https://tayy.mr/privacy"),
            BankilyEnabled: Read("bankilyEnabled", false),
            BookingDays: Read("bookingDays", DefaultBookingDays));

        response.Headers.CacheControl = "public, max-age=60";
        return TypedResults.Ok(config);
    }
}
