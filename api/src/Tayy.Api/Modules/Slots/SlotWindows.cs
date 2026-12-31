using Microsoft.EntityFrameworkCore;
using Tayy.Api.Infrastructure.Database;

namespace Tayy.Api.Modules.Slots;

/// <summary>What happened to a request for a place. Full and Closed are the codes slot_full and slot_closed.</summary>
public enum PlaceResult
{
    Taken,
    Full,
    Closed,
}

/// <summary>
/// Opens pickup windows from the weekly ones, and takes places in them.
/// Nouakchott is UTC+0 all year, so the hours of a window are UTC hours.
/// </summary>
public static class SlotWindows
{
    public const int DaysAhead = 7;

    /// <summary>
    /// Creates the missing windows from <paramref name="today"/> to seven days ahead; returns how many.
    /// Running it again, or twice at once, changes nothing: a window that exists keeps its places and its state.
    /// </summary>
    public static async Task<int> OpenAsync(TayyDb db, DateOnly today, CancellationToken cancellationToken)
    {
        var weekly = await db.SlotTemplates.AsNoTracking().Where(t => t.IsActive).ToListAsync(cancellationToken);
        var opened = 0;
        for (var ahead = 0; ahead <= DaysAhead; ahead++)
        {
            var day = today.AddDays(ahead);
            foreach (var window in weekly.Where(t => t.Weekday == (int)day.DayOfWeek))
            {
                var startsAt = day.ToDateTime(window.StartsAt, DateTimeKind.Utc);
                var back = day.AddDays(window.ReturnDays);
                opened += await db.Database.ExecuteSqlInterpolatedAsync($"""
                    insert into slots (id, day, starts_at, ends_at, bookable_until, return_due_at, laundry_due_at, capacity)
                    values ({Guid.CreateVersion7()}, {day}, {startsAt}, {day.ToDateTime(window.EndsAt, DateTimeKind.Utc)},
                            {startsAt.AddMinutes(-window.CutoffMinutes)}, {back.ToDateTime(window.ReturnBy, DateTimeKind.Utc)},
                            {back.ToDateTime(window.LaundryReadyBy, DateTimeKind.Utc)}, {window.Capacity})
                    on conflict (day, starts_at) do nothing
                    """, cancellationToken);
            }
        }

        return opened;
    }

    /// <summary>
    /// Takes one place, in the caller's transaction when there is one. A single guarded statement, never read-then-write:
    /// however many people ask at once, no more get in than there are places.
    /// </summary>
    public static async Task<PlaceResult> TakePlaceAsync(TayyDb db, Guid slotId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var at = now.UtcDateTime;
        var taken = await db.Database.ExecuteSqlInterpolatedAsync($"""
            update slots set reserved = reserved + 1
            where id = {slotId} and not is_closed and reserved < capacity and bookable_until > {at}
            """, cancellationToken) == 1;
        if (taken)
        {
            return PlaceResult.Taken;
        }

        // Only to say why; the refusal above already stands.
        var stillOpen = await db.Slots.AnyAsync(s => s.Id == slotId && !s.IsClosed && s.BookableUntil > at, cancellationToken);
        return stillOpen ? PlaceResult.Full : PlaceResult.Closed;
    }
}
