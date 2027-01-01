using System.Text.Json.Nodes;
using Microsoft.AspNetCore.Http.HttpResults;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Modules.Settings;

namespace Thiyabi.Api.Modules.Public;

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
/// getPublicConfig. Most fields are one row of app_settings, read through SettingValues.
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
        ThiyabiDb db, IConfiguration configuration, HttpResponse response, CancellationToken cancellationToken)
    {
        var config = Shown(await SettingValues.LoadAsync(db, cancellationToken), configuration);
        response.Headers.CacheControl = "public, max-age=60";
        return TypedResults.Ok(config);
    }

    /// <summary>The settings with their starting values, also for the page that changes them.</summary>
    internal static PublicConfig Shown(SettingValues settings, IConfiguration configuration) =>
        new(
            Maintenance: settings.Read("maintenance", false),
            MaintenanceMessage: settings.Read<Name?>("maintenanceMessage", null),
            MinVersion: settings.Read("minVersion", new JsonObject()),
            SupportWhatsApp: settings.Read("supportWhatsApp", configuration["Support:WhatsApp"] ?? "+22245000000"),
            SupportHours: settings.Read("supportHours", "08:00-22:00"),
            TermsVersion: configuration["Terms:Version"] ?? "",
            TermsUrl: settings.Read("termsUrl", "https://thiyabi.mr/terms"),
            PrivacyUrl: settings.Read("privacyUrl", "https://thiyabi.mr/privacy"),
            BankilyEnabled: settings.Read("bankilyEnabled", false),
            BookingDays: settings.Read("bookingDays", DefaultBookingDays));
}
