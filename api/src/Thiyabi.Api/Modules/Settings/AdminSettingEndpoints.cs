using System.Security.Cryptography;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Bankily;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Public;
using Thiyabi.Api.Modules.SignIn;

namespace Thiyabi.Api.Modules.Settings;

/// <summary>Contract: AppSettings. Each field is one row of app_settings with the same name.</summary>
public sealed record AppSettings(
    bool Maintenance, Name? MaintenanceMessage, bool BookingOpen, int BookingDays, JsonObject MinVersion, int DeliveryFee,
    int? FreeDeliveryFrom, int MinimumOrder, int AveragePiecesPerBag, int ClaimWindowHours, string SupportWhatsApp, string SupportHours,
    bool BankilyEnabled);

/// <summary>Contract: AppSettings as it arrives, so a missing field is refused instead of read as false or zero.</summary>
public sealed record AppSettingsInput(
    bool? Maintenance, NameInput? MaintenanceMessage, bool? BookingOpen, int? BookingDays, JsonObject? MinVersion, int? DeliveryFee,
    int? FreeDeliveryFrom, int? MinimumOrder, int? AveragePiecesPerBag, int? ClaimWindowHours, string? SupportWhatsApp, string? SupportHours,
    bool? BankilyEnabled);

/// <summary>
/// getSettings and updateSettings: "Contrôle de l'application", for the owner. The version of the settings travels in the
/// ETag header, and comes back in If-Match.
/// </summary>
public static partial class AdminSettingEndpoints
{
    private const int DaysWindowsAreOpen = 7; // OpenWindowsJob creates them that far ahead

    public static RouteGroupBuilder MapAdminSettings(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/settings", GetSettings).WithName("getSettings").RequirePermission(Permissions.SettingsManage);
        adminApi.MapPut("/settings", UpdateSettings).WithName("updateSettings").RequirePermission(Permissions.SettingsManage);
        return adminApi;
    }

    private static async Task<Ok<AppSettings>> GetSettings(
        ThiyabiDb db, IConfiguration configuration, HttpResponse response, CancellationToken cancellationToken)
    {
        var settings = await Read(db, configuration, cancellationToken);
        response.Headers.ETag = VersionOf(settings);
        return TypedResults.Ok(settings);
    }

    private static async Task<Results<Ok<AppSettings>, ProblemHttpResult>> UpdateSettings(
        AppSettingsInput body, [FromHeader(Name = "If-Match")] string? version, HttpContext http, ThiyabiDb db, IConfiguration configuration,
        IBankily bankily, TimeProvider time, CancellationToken cancellationToken)
    {
        var errors = Check(body);
        if (body.BankilyEnabled == true && !bankily.IsConfigured) errors["bankilyEnabled"] = ["not_configured"];
        if (string.IsNullOrWhiteSpace(version)) errors["If-Match"] = ["required"];
        if (errors.Count > 0)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
        }

        // One owner after the other: the second one reads what the first one left. Readers are not stopped.
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        await db.Database.ExecuteSqlRawAsync("lock table app_settings in share row exclusive mode", cancellationToken);
        var before = await Read(db, configuration, cancellationToken);
        if (VersionOf(before).Trim('"') != version!.Trim().Trim('"'))
        {
            return Problems.Refuse(StatusCodes.Status412PreconditionFailed, ErrorCodes.VersionConflict, "Someone changed the settings");
        }

        var after = new AppSettings(
            body.Maintenance!.Value,
            body.MaintenanceMessage is null ? null : new Name(body.MaintenanceMessage.Ar!.Trim(), body.MaintenanceMessage.Fr!.Trim()),
            body.BookingOpen!.Value, body.BookingDays!.Value, body.MinVersion!, body.DeliveryFee!.Value, body.FreeDeliveryFrom,
            body.MinimumOrder!.Value, body.AveragePiecesPerBag!.Value, body.ClaimWindowHours!.Value, body.SupportWhatsApp!,
            body.SupportHours!.Trim(), body.BankilyEnabled!.Value);
        await Save(db, http, before, after, time.GetUtcNow(), cancellationToken);
        var saved = await Read(db, configuration, cancellationToken); // jsonb may reorder keys, and the version counts them
        await transaction.CommitAsync(cancellationToken);

        http.Response.Headers.ETag = VersionOf(saved);
        return TypedResults.Ok(saved);
    }

    /// <summary>Writes only the rows that change, with one line of history that shows them before and after.</summary>
    private static async Task Save(
        ThiyabiDb db, HttpContext http, AppSettings before, AppSettings after, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var old = JsonSerializer.SerializeToNode(before, JsonSerializerOptions.Web)!.AsObject();
        var changed = JsonSerializer.SerializeToNode(after, JsonSerializerOptions.Web)!.AsObject()
            .Where(field => !JsonNode.DeepEquals(field.Value, old[field.Key]))
            .ToDictionary(field => field.Key, field => field.Value);
        if (changed.Count == 0)
        {
            return;
        }

        var keys = changed.Keys.ToList();
        var rows = await db.AppSettings.Where(s => keys.Contains(s.Key)).ToDictionaryAsync(s => s.Key, cancellationToken);
        foreach (var (key, value) in changed)
        {
            if (!rows.TryGetValue(key, out var row))
            {
                row = new AppSetting { Key = key };
                db.AppSettings.Add(row);
            }

            row.Value = value?.ToJsonString() ?? "null";
            row.UpdatedBy = Sessions.UserId(http.User);
            row.UpdatedAt = now.UtcDateTime;
        }

        Audit.Add(db, http, now, "settings.changed", "app_settings", null, keys.ToDictionary(key => key, key => old[key]), changed);
        await db.SaveChangesAsync(cancellationToken);
    }

    private static async Task<AppSettings> Read(ThiyabiDb db, IConfiguration configuration, CancellationToken cancellationToken)
    {
        var settings = await SettingValues.LoadAsync(db, cancellationToken);
        var shown = ConfigEndpoints.Shown(settings, configuration);
        return new AppSettings(
            shown.Maintenance, shown.MaintenanceMessage, settings.Read("bookingOpen", true), shown.BookingDays, shown.MinVersion,
            settings.Delivery.Fee, settings.Delivery.FreeFrom, settings.Read("minimumOrder", 0), settings.Read("averagePiecesPerBag", 10),
            settings.Read("claimWindowHours", 48), shown.SupportWhatsApp, shown.SupportHours, shown.BankilyEnabled);
    }

    private static Dictionary<string, string[]> Check(AppSettingsInput body)
    {
        var errors = new Dictionary<string, string[]>();
        if (body.Maintenance is null) errors["maintenance"] = ["required"];
        if (body.BookingOpen is null) errors["bookingOpen"] = ["required"];
        if (body.BankilyEnabled is null) errors["bankilyEnabled"] = ["required"];
        if (body.MaintenanceMessage is { } message
            && (message.Ar?.Trim().Length is not (>= 1 and <= 300) || message.Fr?.Trim().Length is not (>= 1 and <= 300)))
        {
            errors["maintenanceMessage"] = ["length:1-300"];
        }

        if (body.BookingDays is not (>= 1 and <= DaysWindowsAreOpen)) errors["bookingDays"] = [$"between:1-{DaysWindowsAreOpen}"];
        if (body.MinVersion is null || !IsVersions(body.MinVersion)) errors["minVersion"] = ["format"];
        if (body.DeliveryFee is not (>= 0 and <= 10_000)) errors["deliveryFee"] = ["between:0-10000"];
        if (body.FreeDeliveryFrom is < 0 or > 1_000_000) errors["freeDeliveryFrom"] = ["between:0-1000000"];
        if (body.MinimumOrder is not (>= 0 and <= 1_000_000)) errors["minimumOrder"] = ["between:0-1000000"];
        if (body.AveragePiecesPerBag is not (>= 1 and <= 100)) errors["averagePiecesPerBag"] = ["between:1-100"];
        if (body.ClaimWindowHours is not (>= 1 and <= 720)) errors["claimWindowHours"] = ["between:1-720"];
        if (body.SupportWhatsApp is null || !CodeEndpoints.Phone().IsMatch(body.SupportWhatsApp)) errors["supportWhatsApp"] = ["mauritanian_phone"];
        if (body.SupportHours?.Trim().Length is not (>= 1 and <= 60)) errors["supportHours"] = ["length:1-60"];
        return errors;
    }

    /// <summary>By app, then by platform: {"customer": {"android": "1.2.0"}}. A typing mistake here would lock every phone out.</summary>
    private static bool IsVersions(JsonObject versions) =>
        versions.All(app => app.Key is "customer" or "driver" or "laundry" && app.Value is JsonObject platforms
            && platforms.All(p => p.Key is "android" or "ios" && p.Value is JsonValue value && value.TryGetValue(out string? version)
                && VersionFormat().IsMatch(version)));

    private static string VersionOf(AppSettings settings) =>
        $"\"{Convert.ToHexStringLower(SHA256.HashData(JsonSerializer.SerializeToUtf8Bytes(settings, JsonSerializerOptions.Web)))[..16]}\"";

    [GeneratedRegex(@"^\d{1,4}\.\d{1,4}\.\d{1,4}$")]
    private static partial Regex VersionFormat();
}
