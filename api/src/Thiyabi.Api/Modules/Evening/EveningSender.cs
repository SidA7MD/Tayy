using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Api.Modules.Partners;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Evening;

/// <summary>Contract: NotSent. Why one order still waits: laundry_paused, laundry_over_capacity, no_driver or on_hold.</summary>
public sealed record NotSent(string OrderCode, string Reason);

/// <summary>Contract: EveningSent.</summary>
public sealed record EveningSent(int Sent, List<NotSent> NotSent);

/// <summary>Sends every order of tonight to one laundry and one driver, and plans the trip.</summary>
public static class EveningSender
{
    /// <summary>
    /// With a laundry chosen by hand, that one or none. By itself, the laundry of the plan, and another with room only when it
    /// is full: the fewer laundries, the shorter the evening. Each order is sent alone, so one that cannot be does not stop the others.
    /// </summary>
    public static async Task<EveningSent> SendAsync(
        ThiyabiDb db, EveningPlan? plan, Guid? laundryId, Guid? driverId, bool acceptOverCapacity, Actor actor, bool byItself, DateTimeOffset now,
        CancellationToken cancellationToken)
    {
        var (at, end) = (now.UtcDateTime, RoundPlanner.Today(now).AddDays(1).ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc));
        var waiting = await db.Orders.AsNoTracking()
            .Where(o => o.Status == OrderStatus.Placed && o.PickupTo > at && o.PickupFrom < end)
            .OrderBy(o => o.Number).Select(o => new { o.Id, Code = o.Code! }).ToListAsync(cancellationToken);
        var notSent = new List<NotSent>();
        var drivers = new HashSet<Guid>();
        foreach (var one in waiting)
        {
            db.ChangeTracker.Clear();
            await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
            var order = await OrderMoves.LockAsync(db, one.Id, cancellationToken);
            if (order is null || order.Status != OrderStatus.Placed)
            {
                continue; // someone was faster
            }

            if (order.OnHold)
            {
                notSent.Add(new NotSent(one.Code, "on_hold"));
                continue;
            }

            // Two orders sent at once to one laundry wait for each other: each sees the load the other left.
            await db.Database.ExecuteSqlRawAsync("select 1 from laundries order by id for update", cancellationToken);
            var pieces = await LaundryLoads.ExpectedAsync(db, one.Id, cancellationToken);
            var laundries = await LaundryLoads.BestFirstAsync(db, one.Id, pieces, cancellationToken);
            bool Room(LaundryLoad l) => l.AcceptingJobs && (acceptOverCapacity || l.Load + pieces <= l.Capacity);
            var wanted = laundries.SingleOrDefault(l => l.Id == (laundryId ?? plan?.LaundryId));
            var laundry = wanted is not null && Room(wanted) ? wanted : laundryId is null ? laundries.FirstOrDefault(Room) : null;
            if (laundry is null)
            {
                notSent.Add(new NotSent(
                    one.Code, (wanted ?? laundries.FirstOrDefault())?.AcceptingJobs == true ? "laundry_over_capacity" : "laundry_paused"));
                continue;
            }

            if (await DriverAsync(db, driverId ?? plan?.DriverId, driverId is not null, order.ZoneId, cancellationToken) is not { } driver)
            {
                notSent.Add(new NotSent(one.Code, "no_driver"));
                continue;
            }

            await DispatchEndpoints.SendAsync(db, order, laundry, driver, actor, byItself, now, cancellationToken);
            await transaction.CommitAsync(cancellationToken);
            drivers.Add(driver.Id);
        }

        foreach (var driver in drivers)
        {
            db.ChangeTracker.Clear();
            await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
            await RoundPlanner.ArrangeAsync(db, driver, RoundPlanner.Today(now), now, cancellationToken);
            await db.SaveChangesAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);
        }

        db.ChangeTracker.Clear();
        return new EveningSent(await CountSentAsync(db, waiting.ConvertAll(o => o.Id), cancellationToken), notSent);
    }

    private static Task<int> CountSentAsync(ThiyabiDb db, List<Guid> ids, CancellationToken cancellationToken) =>
        db.Orders.CountAsync(o => ids.Contains(o.Id) && o.Status == OrderStatus.Dispatched, cancellationToken);

    /// <summary>The one that was chosen, else whoever serves the district, is on duty, and has the least to do.</summary>
    private static async Task<(Guid Id, string Name)?> DriverAsync(
        ThiyabiDb db, Guid? wanted, bool onlyThatOne, Guid zoneId, CancellationToken cancellationToken)
    {
        var drivers = await db.Drivers.AsNoTracking().Where(d => d.User.Status == "active")
            .Select(d => new
            {
                d.UserId,
                d.User.FullName,
                d.OnDuty,
                Serves = d.Zones.Any(z => z.Id == zoneId),
                Left = d.Stops.Count(s => s.Status == "pending"),
            })
            .ToListAsync(cancellationToken);
        var driver = drivers.SingleOrDefault(d => d.UserId == wanted)
            ?? (onlyThatOne
                ? null
                : drivers.OrderByDescending(d => d.Serves).ThenByDescending(d => d.OnDuty).ThenBy(d => d.Left).ThenBy(d => d.UserId).FirstOrDefault());
        return driver is null ? null : (driver.UserId, driver.FullName);
    }
}

/// <summary>
/// Every minute, in the worker: once booking has closed, the orders that nobody has sent go to the laundry of the plan. Those that
/// do not fit stay, and the admin says so on every page.
/// </summary>
public sealed class EveningJob(IServiceScopeFactory scopes, TimeProvider time, ILogger<EveningJob> logger) : BackgroundService
{
    private static readonly TimeSpan Every = TimeSpan.FromMinutes(1);

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(Every, time);
        do
        {
            try
            {
                await using var scope = scopes.CreateAsyncScope();
                var sent = await RunAsync(scope.ServiceProvider.GetRequiredService<ThiyabiDb>(), time.GetUtcNow(), stoppingToken);
                if (sent is { Sent: > 0 } or { NotSent.Count: > 0 })
                {
                    logger.LogInformation("Evening: {Sent} orders sent, {Left} not", sent.Sent, sent.NotSent.Count);
                }
            }
            catch (Exception e) when (!stoppingToken.IsCancellationRequested)
            {
                logger.LogError(e, "The orders of the evening were not sent");
            }
        }
        while (await timer.WaitForNextTickAsync(stoppingToken));
    }

    /// <summary>Null when there is nothing to do: no plan, not by itself, or booking is still open. The history names who saved the plan.</summary>
    public static async Task<EveningSent?> RunAsync(ThiyabiDb db, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var plan = await EveningPlan.LoadAsync(db, cancellationToken);
        var owner = await db.AppSettings.Where(s => s.Key == EveningPlan.Key).Select(s => s.UpdatedBy).SingleOrDefaultAsync(cancellationToken);
        return plan is { AutoSend: true } && owner is { } userId && now.UtcDateTime >= EveningPlan.On(RoundPlanner.Today(now), plan.BookUntil)
            ? await EveningSender.SendAsync(db, plan, null, null, false, new Actor(ActorKind.Admin, userId), true, now, cancellationToken)
            : null;
    }
}
