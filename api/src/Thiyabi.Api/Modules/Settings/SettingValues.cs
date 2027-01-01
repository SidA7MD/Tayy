using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Settings;

/// <summary>
/// The rows of app_settings, keyed by their contract name and holding a JSON value.
/// A missing row takes the starting value of docs/02-product.md, so a fresh database answers sensibly.
/// </summary>
public sealed class SettingValues(IReadOnlyDictionary<string, string> rows)
{
    public static async Task<SettingValues> LoadAsync(ThiyabiDb db, CancellationToken cancellationToken) =>
        new(await db.AppSettings.AsNoTracking().ToDictionaryAsync(s => s.Key, s => s.Value, cancellationToken));

    public DeliveryTerms Delivery => new(Read("deliveryFee", 0), Read<int?>("freeDeliveryFrom", null));

    public T Read<T>(string key, T otherwise) =>
        rows.TryGetValue(key, out var json) && JsonSerializer.Deserialize<T>(json, JsonSerializerOptions.Web) is { } value
            ? value
            : otherwise;
}
