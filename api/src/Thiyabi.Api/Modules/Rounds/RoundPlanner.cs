using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Rounds;

/// <summary>The four kinds of stop, spelled as the contract and the database spell them.</summary>
public static class StopType
{
    public const string Pickup = "pickup";
    public const string Dropoff = "laundry_dropoff";
    public const string Collect = "laundry_collect";
    public const string Delivery = "delivery";
}

/// <summary>Puts the stops of an order in a driver's round. The caller holds the order's lock, saves and commits.</summary>
public static class RoundPlanner
{
    /// <summary>
    /// The pickup and the drop-off, at the end of the round of the pickup's day. The same driver keeps the stops as they are.
    /// Bags that a closed laundry did not take need only a new drop-off, today.
    /// </summary>
    public static async Task PlanPickupAsync(ThiyabiDb db, Order order, Guid driverId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        if (order.Status == OrderStatus.PickedUp)
        {
            await AppendAsync(db, order, driverId, Today(now), [StopType.Dropoff], now, cancellationToken);
            return;
        }

        var live = await LiveAsync(db, order.Id, cancellationToken);
        if (live.Count == 2 && live.All(s => s.DriverId == driverId))
        {
            return;
        }

        await CancelAsync(db, live, cancellationToken);
        await AppendAsync(db, order, driverId, DateOnly.FromDateTime(order.PickupFrom), [StopType.Pickup, StopType.Dropoff], now, cancellationToken);
    }

    /// <summary>
    /// "Ready laundry plans its own way back": the driver who brought the bags fetches them, on the day they were promised.
    /// Nothing happens when a way back exists, or when that driver no longer works: dispatch chooses.
    /// </summary>
    public static async Task PlanWayBackAsync(ThiyabiDb db, Order order, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var live = await LiveAsync(db, order.Id, cancellationToken);
        if (live.Any(s => s.Type is StopType.Collect or StopType.Delivery))
        {
            return;
        }

        var driverId = live.OrderByDescending(s => s.Type == StopType.Dropoff).Select(s => (Guid?)s.DriverId).FirstOrDefault();
        if (driverId is null || !await db.Users.AnyAsync(u => u.Id == driverId && u.Status == "active", cancellationToken))
        {
            return;
        }

        var promised = DateOnly.FromDateTime(order.ReturnDueAt);
        await AddWayBackAsync(db, order, driverId.Value, promised < Today(now) ? Today(now) : promised, now, cancellationToken);
    }

    /// <summary>Another driver or another day. False, with nothing changed, once a driver has started the way back.</summary>
    public static async Task<bool> TryPlanWayBackAsync(
        ThiyabiDb db, Order order, Guid driverId, DateOnly day, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var old = (await LiveAsync(db, order.Id, cancellationToken))
            .Where(s => s.Type is StopType.Collect or StopType.Delivery && s.Status != "done").ToList();
        if (order.Status != OrderStatus.Ready || old.Any(s => s.Status != "pending"))
        {
            return false;
        }

        await CancelAsync(db, old, cancellationToken);
        await AddWayBackAsync(db, order, driverId, day, now, cancellationToken);
        return true;
    }

    /// <summary>After a delivery that failed, the bags wait at the office: there is nothing to fetch from the laundry.</summary>
    private static async Task AddWayBackAsync(
        ThiyabiDb db, Order order, Guid driverId, DateOnly day, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var atLaundry = await db.OrderBags.AnyAsync(b => b.OrderId == order.Id && b.HeldBy == "laundry", cancellationToken);
        await AppendAsync(db, order, driverId, day, atLaundry ? [StopType.Collect, StopType.Delivery] : [StopType.Delivery], now, cancellationToken);
    }

    private static async Task AppendAsync(
        ThiyabiDb db, Order order, Guid driverId, DateOnly day, string[] types, DateTimeOffset now, CancellationToken cancellationToken)
    {
        // Two orders given at once to one driver wait for each other, so each takes its own place in the round.
        await db.Database.ExecuteSqlInterpolatedAsync($"select 1 from drivers where user_id = {driverId} for update", cancellationToken);
        var last = await db.Stops.Where(s => s.DriverId == driverId && s.Day == day).MaxAsync(s => (int?)s.Position, cancellationToken) ?? 0;
        var before = await db.Stops.Where(s => s.OrderId == order.Id && s.Status == "failed").Select(s => s.Type).ToListAsync(cancellationToken);
        foreach (var type in types)
        {
            db.Stops.Add(new Stop
            {
                Id = Guid.CreateVersion7(now),
                OrderId = order.Id,
                DriverId = driverId,
                Type = type,
                Day = day,
                Position = ++last,
                Status = "pending",
                WindowFrom = type == StopType.Pickup ? order.PickupFrom : null,
                WindowTo = type switch
                {
                    StopType.Pickup => order.PickupTo,
                    StopType.Delivery => order.ReturnDueAt,
                    _ => null,
                },
                Attempt = before.Count(t => t == type) + 1,
            });
        }
    }

    /// <summary>Saved before the new ones: the database allows one live stop of each kind.</summary>
    private static async Task CancelAsync(ThiyabiDb db, List<Stop> stops, CancellationToken cancellationToken)
    {
        foreach (var stop in stops)
        {
            stop.Status = "cancelled";
        }

        await db.SaveChangesAsync(cancellationToken);
    }

    private static Task<List<Stop>> LiveAsync(ThiyabiDb db, Guid orderId, CancellationToken cancellationToken) =>
        db.Stops.Where(s => s.OrderId == orderId && s.Status != "failed" && s.Status != "cancelled").ToListAsync(cancellationToken);

    /// <summary>Nouakchott is UTC all year.</summary>
    public static DateOnly Today(DateTimeOffset now) => DateOnly.FromDateTime(now.UtcDateTime);
}
