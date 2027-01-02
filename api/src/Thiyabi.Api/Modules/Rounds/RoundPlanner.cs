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

/// <summary>
/// Puts the stops of an order in a driver's round. The caller holds the order's lock, saves and commits.
/// A round is one trip: every pickup, then each laundry once, to leave bags and take the clean ones, then every delivery.
/// </summary>
public static class RoundPlanner
{
    /// <summary>
    /// The pickup and the drop-off, in the round of the pickup's day. The same driver keeps the stops as they are.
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
        var added = new List<Guid>();
        var before = await db.Stops.Where(s => s.OrderId == order.Id && s.Status == "failed").Select(s => s.Type).ToListAsync(cancellationToken);
        foreach (var type in types)
        {
            var id = Guid.CreateVersion7(now);
            added.Add(id);
            db.Stops.Add(new Stop
            {
                Id = id,
                OrderId = order.Id,
                DriverId = driverId,
                Type = type,
                Day = day,
                Position = int.MaxValue, // its place comes below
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

        await db.SaveChangesAsync(cancellationToken);
        await InsertAsync(db, driverId, day, added, cancellationToken);
    }

    /// <summary>A stop with what decides its place.</summary>
    private sealed record Spot(Stop Stop, Place Place, Guid? LaundryId)
    {
        /// <summary>The pickups, then the laundries, then the deliveries.</summary>
        public int Part => Stop.Type switch { StopType.Pickup => 0, StopType.Delivery => 2, _ => 1 };
    }

    /// <summary>
    /// Gives new stops their place where the trip gets longer the least. The others keep their order, which dispatch may have
    /// chosen. The stops are saved, and the driver's row is locked.
    /// </summary>
    internal static async Task InsertAsync(ThiyabiDb db, Guid driverId, DateOnly day, List<Guid> added, CancellationToken cancellationToken)
    {
        var spots = await SpotsAsync(db.Stops.Where(s => s.DriverId == driverId && s.Day == day), cancellationToken);
        var round = spots.Where(s => !added.Contains(s.Stop.Id)).ToList();
        foreach (var spot in spots.Where(s => added.Contains(s.Stop.Id)).OrderBy(s => s.Part).ThenBy(s => s.Stop.Type == StopType.Collect))
        {
            round.Insert(PlaceFor(round, spot), spot);
        }

        Number(round);
    }

    private static int PlaceFor(List<Spot> round, Spot added)
    {
        // What the driver has begun stays before it.
        var first = round.FindLastIndex(s => s.Stop.Status != "pending") + 1;
        var places = round.ConvertAll(s => s.Place);
        if (added.Part == 0)
        {
            var end = round.FindIndex(first, s => s.Part > 0);
            end = end < 0 ? round.Count : end;
            while (first < end && round[first].Stop.WindowFrom < added.Stop.WindowFrom) first++;
            var last = first;
            while (last < end && round[last].Stop.WindowFrom == added.Stop.WindowFrom) last++;
            return RoutePath.Cheapest(places, added.Place, first, last);
        }

        if (added.Part == 1)
        {
            bool Same(Spot s) => s.Part == 1 && s.LaundryId == added.LaundryId && s.Stop.Status == "pending";
            var after = round.FindLastIndex(s => Same(s) && (added.Stop.Type == StopType.Collect || s.Stop.Type == StopType.Dropoff));
            if (after >= first)
            {
                return after + 1; // the same visit
            }

            var visit = round.FindIndex(first, Same);
            if (visit >= 0)
            {
                return visit;
            }
        }

        var laundries = Math.Max(first, round.FindLastIndex(s => s.Part < 2 && s.Stop.Status == "pending") + 1);
        return added.Part == 1 ? laundries : RoutePath.Cheapest(places, added.Place, laundries, round.Count);
    }

    /// <summary>
    /// Plans the whole trip again, the shortest way. What the driver has begun or finished stays where it is, and what was left
    /// of the days before joins today.
    /// </summary>
    public static async Task ArrangeAsync(ThiyabiDb db, Guid driverId, DateOnly day, DateTimeOffset now, CancellationToken cancellationToken)
    {
        await db.Database.ExecuteSqlInterpolatedAsync($"select 1 from drivers where user_id = {driverId} for update", cancellationToken);
        var spots = await SpotsAsync(Rounds.StopsOf(db, driverId, day, Today(now)), cancellationToken);
        foreach (var spot in spots)
        {
            spot.Stop.Day = day;
        }

        var round = spots.Where(s => s.Stop.Status != "pending").ToList();
        var left = spots.Where(s => s.Stop.Status == "pending").ToList();
        var laundries = left.Where(s => s.Part == 1).GroupBy(s => s.LaundryId).OrderByDescending(g => g.Count()).ThenBy(g => g.Key).ToList();

        // The pickups end near the laundry, and the deliveries start there.
        foreach (var window in left.Where(s => s.Part == 0).GroupBy(s => s.Stop.WindowFrom).OrderBy(g => g.Key))
        {
            var pickups = window.ToList();
            var end = laundries.Count > 0 ? laundries[0].First().Place : pickups[^1].Place;
            round.AddRange(RoutePath.From(end, pickups.ConvertAll(s => s.Place)).AsEnumerable().Reverse().Select(i => pickups[i]));
        }

        if (laundries.Count > 0)
        {
            foreach (var i in RoutePath.From(laundries[0].First().Place, laundries.ConvertAll(g => g.First().Place)))
            {
                round.AddRange(laundries[i].OrderBy(s => s.Stop.Type == StopType.Collect).ThenBy(s => s.Stop.Position));
            }
        }

        var deliveries = left.Where(s => s.Part == 2).ToList();
        if (deliveries.Count > 0)
        {
            var start = round.Count > 0 ? round[^1].Place : deliveries[0].Place;
            round.AddRange(RoutePath.From(start, deliveries.ConvertAll(s => s.Place)).Select(i => deliveries[i]));
        }

        Number(round);
    }

    private static void Number(List<Spot> round)
    {
        foreach (var (i, spot) in round.Index())
        {
            spot.Stop.Position = i + 1;
        }
    }

    private static async Task<List<Spot>> SpotsAsync(IQueryable<Stop> stops, CancellationToken cancellationToken) =>
    [
        .. (await stops.Where(s => s.Status != "cancelled").OrderBy(s => s.Day).ThenBy(s => s.Position).ThenBy(s => s.Id)
            .Include(s => s.Order).ThenInclude(o => o.Laundry)
            .ToListAsync(cancellationToken))
            .Select(s => new Spot(
                s, Rounds.AtLaundry(s.Type) && s.Order.Laundry is { } laundry
                    ? new Place(laundry.Location.Y, laundry.Location.X)
                    : new Place(s.Order.Location.Y, s.Order.Location.X),
                s.Order.LaundryId)),
    ];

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
