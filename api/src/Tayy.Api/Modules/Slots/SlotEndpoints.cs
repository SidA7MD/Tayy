using System.Text.Json;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Modules.Public;

namespace Tayy.Api.Modules.Slots;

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

    private static async Task<Ok<List<SlotDay>>> ListSlots(TayyDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var now = time.GetUtcNow().UtcDateTime;
        var today = DateOnly.FromDateTime(now);
        var setting = await db.AppSettings.AsNoTracking().Where(s => s.Key == "bookingDays").Select(s => s.Value)
            .SingleOrDefaultAsync(cancellationToken);
        var days = setting is null ? ConfigEndpoints.DefaultBookingDays : JsonSerializer.Deserialize<int>(setting);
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
        return TypedResults.Ok(Enumerable.Range(0, days).Select(today.AddDays).Select(day => new SlotDay(day, [.. byDay[day]])).ToList());
    }
}
