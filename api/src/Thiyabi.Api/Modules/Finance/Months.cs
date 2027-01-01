using System.Globalization;

namespace Thiyabi.Api.Modules.Finance;

/// <summary>A month asked for as 2026-12. Nouakchott keeps UTC all year, so its days and ours are the same.</summary>
public sealed record Month(string Name, DateTime From, DateTime Until)
{
    /// <summary>This month when none is asked for; null when it cannot be read.</summary>
    public static Month? Of(string? asked, DateTimeOffset now)
    {
        var name = asked ?? now.UtcDateTime.ToString("yyyy-MM", CultureInfo.InvariantCulture);
        return DateTime.TryParseExact(
            name + "-01", "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.AssumeUniversal | DateTimeStyles.AdjustToUniversal, out var from)
            && from.Year is >= 2020 and < 2100
                ? new Month(name, from, from.AddMonths(1))
                : null;
    }
}
