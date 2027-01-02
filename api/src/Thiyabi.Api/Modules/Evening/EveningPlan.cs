using System.Globalization;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Modules.Public;
using Thiyabi.Api.Modules.Settings;
using SlotRow = Thiyabi.Api.Infrastructure.Database.Entities.Slot;

namespace Thiyabi.Api.Modules.Evening;

/// <summary>
/// Contract: EveningPlan. One pickup an evening, and the clothes of the evening before go back: book, collect, one visit to
/// each laundry, deliver. Hours are "18:00"; weekday 0 is Sunday. One row of app_settings; without it, the weekly windows
/// work as they are.
/// </summary>
public sealed record EveningPlan(
    bool Active, string BookFrom, string BookUntil, string CollectFrom, string CollectUntil, string ReadyBy, string WarnAt,
    string DeliverFrom, string DeliverUntil, int Places, int MinutesPerVisit, List<int> Weekdays, Guid? LaundryId, Guid? DriverId, bool AutoSend)
{
    public const string Key = "eveningPlan";

    /// <summary>What the page proposes before the plan is saved for the first time.</summary>
    public static readonly EveningPlan Proposed = new(
        Active: false, "08:00", "18:00", "18:00", "20:00", ReadyBy: "19:30", WarnAt: "16:00", "20:00", DeliverUntil: "23:59", Places: 8,
        MinutesPerVisit: 12, [0, 1, 2, 3, 4, 5, 6], LaundryId: null, DriverId: null, AutoSend: true);

    /// <summary>Null until the owner has saved one.</summary>
    public static EveningPlan? Read(SettingValues settings) => settings.Read<EveningPlan?>(Key, null);

    public static async Task<EveningPlan?> LoadAsync(ThiyabiDb db, CancellationToken cancellationToken) =>
        Read(await SettingValues.LoadAsync(db, cancellationToken));

    /// <summary>An hour of the plan on one day. Nouakchott is UTC all year.</summary>
    public static DateTime On(DateOnly day, string hour) => day.ToDateTime(HourOf(hour)!.Value, DateTimeKind.Utc);

    /// <summary>Customers book the pickup of an evening on that day only, from this moment on.</summary>
    public DateTime OpensAt(DateOnly day) => On(day, BookFrom);

    public static TimeOnly? HourOf(string? text) =>
        TimeOnly.TryParseExact(text, "HH:mm", CultureInfo.InvariantCulture, DateTimeStyles.None, out var hour) ? hour : null;
}

/// <summary>Contract: BookingState. State is open, full or closed. OpensAt says when it opens again, when that is known.</summary>
public sealed record BookingState(string State, DateTime? ClosesAt, DateTime? OpensAt);

/// <summary>Whether a customer can book now, and until when.</summary>
public static class Bookings
{
    public static async Task<(BookingState Booking, SlotRow? Next)> ReadAsync(
        ThiyabiDb db, SettingValues settings, DateTimeOffset now, CancellationToken cancellationToken)
    {
        if (!settings.Read("bookingOpen", true))
        {
            return (new BookingState("closed", null, null), null);
        }

        var at = now.UtcDateTime;
        var plan = EveningPlan.Read(settings);
        var days = plan is null ? settings.Read("bookingDays", ConfigEndpoints.DefaultBookingDays) : Slots.SlotWindows.DaysAhead + 1;
        var end = DateOnly.FromDateTime(at).AddDays(days);
        var coming = await db.Slots.AsNoTracking()
            .Where(s => s.BookableUntil > at && !s.IsClosed && s.Capacity > 0 && s.Day < end)
            .OrderBy(s => s.StartsAt)
            .ToListAsync(cancellationToken);
        var open = coming.Where(s => plan is null || plan.OpensAt(s.Day) <= at).ToList();
        if (open.FirstOrDefault(s => s.Reserved < s.Capacity) is { } next)
        {
            return (new BookingState("open", next.BookableUntil, null), next);
        }

        var later = plan is null ? null : coming.Select(s => (DateTime?)plan.OpensAt(s.Day)).FirstOrDefault(opens => opens > at);
        return (new BookingState(open.Count > 0 ? "full" : "closed", null, later), null);
    }

    /// <summary>A customer may book this window now. Whoever takes an order by phone is not bound by it.</summary>
    public static async Task<bool> MayBookAsync(
        ThiyabiDb db, SettingValues settings, Guid slotId, DateTimeOffset now, CancellationToken cancellationToken) =>
        EveningPlan.Read(settings) is not { } plan
        || (await db.Slots.AsNoTracking().Where(s => s.Id == slotId).Select(s => (DateOnly?)s.Day).SingleOrDefaultAsync(cancellationToken)
            is { } day && plan.OpensAt(day) <= now.UtcDateTime);
}
