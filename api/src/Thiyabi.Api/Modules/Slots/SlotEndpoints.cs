using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Modules.Evening;
using Thiyabi.Api.Modules.Public;
using Thiyabi.Api.Modules.Settings;

namespace Thiyabi.Api.Modules.Slots;

/// <summary>Contract: Slot. State is open, full, closed or past; the app shows the last three in grey.</summary>
public sealed record Slot(Guid Id, DateTime From, DateTime To, string State, DateTime ReturnBy);

/// <summary>Contract: SlotDay.</summary>
public sealed record SlotDay(DateOnly Day, List<Slot> Slots);

/// <summary>listSlots: today and the next days, as many as the setting bookingDays. Under /v1/customer.</summary>
public static class SlotEndpoints
{
    public static RouteGroupBuilder MapSlots(this RouteGroupBuilder customerApi)
    {
        customerApi.MapGet("/slots", ListSlots).WithName("listSlots");
        return customerApi;
    }

    /// <summary>The same rule as the query below, for a window already read.</summary>
    internal static string StateOf(Infrastructure.Database.Entities.Slot slot, DateTimeOffset now) =>
        slot.BookableUntil <= now.UtcDateTime ? "past" : slot.IsClosed ? "closed" : slot.Reserved >= slot.Capacity ? "full" : "open";

    private static async Task<Ok<List<SlotDay>>> ListSlots(ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var settings = await SettingValues.LoadAsync(db, cancellationToken);
        var now = time.GetUtcNow();
        var days = await ReadAsync(db, settings.Read("bookingDays", ConfigEndpoints.DefaultBookingDays), now, cancellationToken);
        return TypedResults.Ok(EveningPlan.Read(settings) is { } plan
            ? days.ConvertAll(d => plan.OpensAt(d.Day) <= now.UtcDateTime
                ? d
                : d with { Slots = d.Slots.ConvertAll(s => s.State == "open" ? s with { State = "closed" } : s) })
            : days);
    }

    /// <summary>Today and the days after it, each with its windows.</summary>
    internal static async Task<List<SlotDay>> ReadAsync(ThiyabiDb db, int days, DateTimeOffset at, CancellationToken cancellationToken)
    {
        var now = at.UtcDateTime;
        var today = DateOnly.FromDateTime(now);
        var end = today.AddDays(days);

        var slots = await db.Slots.AsNoTracking()
            .Where(s => s.Day >= today && s.Day < end)
            .OrderBy(s => s.StartsAt)
            .Select(s => new
            {
                s.Day,
                Slot = new Slot(s.Id, s.StartsAt, s.EndsAt,
                    s.BookableUntil <= now ? "past" : s.IsClosed ? "closed" : s.Reserved >= s.Capacity ? "full" : "open",
                    s.ReturnDueAt),
            })
            .ToListAsync(cancellationToken);

        // A day without windows is still a day the customer sees.
        var byDay = slots.ToLookup(s => s.Day, s => s.Slot);
        return [.. Enumerable.Range(0, days).Select(today.AddDays).Select(day => new SlotDay(day, [.. byDay[day]]))];
    }
}
