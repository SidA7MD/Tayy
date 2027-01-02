using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>
/// Opens a problem on each order that falls behind, once for each reason, and closes it when the order has caught up
/// (docs/03-api.md, "Background jobs"). Same rule as AdminOrders.Rows, which counts the late orders on every admin page.
/// </summary>
public static class LateAlerts
{
    /// <summary>A laundry says it has the bags within this time after the driver left them.</summary>
    public static readonly TimeSpan ReceiveWithin = TimeSpan.FromMinutes(15);

    /// <summary>
    /// Orders are sent together once booking has closed. From then on the team has this long, also for one that was just booked or
    /// just got a new time.
    /// </summary>
    public static readonly TimeSpan SendWithin = TimeSpan.FromMinutes(15);

    /// <summary>How many were opened. Run again at once, it opens nothing.</summary>
    public static async Task<int> CheckAsync(ThiyabiDb db, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var at = now.UtcDateTime;
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        await FindAsync(db, null, at, cancellationToken);
        await CloseAsync(db, null, at, cancellationToken);
        var opened = await db.Database.ExecuteSqlInterpolatedAsync($"""
            with opened as (
              insert into issues (id, order_id, source, type, description, created_at)
              select gen_random_uuid(), l.order_id, 'system', 'late', l.reason, {at}
              from late_now l
              where not exists (
                select 1 from issues i
                where i.order_id = l.order_id and i.source = 'system' and i.type = 'late' and i.status in ('open', 'in_progress')
                  and i.description = l.reason)
              returning order_id, description)
            insert into order_events (id, order_id, type, actor_kind, data, created_at)
            select gen_random_uuid(), order_id, 'issue_opened', 'system',
                   jsonb_build_object('type', 'late', 'late', description, 'blocks', false), {at}
            from opened
            """, cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return opened;
    }

    /// <summary>
    /// The same for one order that someone has just changed, in their transaction: what is not late any more closes at once,
    /// not at the next check.
    /// </summary>
    public static async Task CatchUpAsync(ThiyabiDb db, Guid orderId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        if (!await db.Issues.AnyAsync(i => i.OrderId == orderId && i.Source == "system" && i.Type == "late" && i.Status == "open", cancellationToken))
        {
            return;
        }

        await FindAsync(db, orderId, now.UtcDateTime, cancellationToken);
        await CloseAsync(db, orderId, now.UtcDateTime, cancellationToken);
    }

    /// <summary>Every reason of every late order, or of one. The table goes with the transaction.</summary>
    private static Task FindAsync(ThiyabiDb db, Guid? orderId, DateTime at, CancellationToken cancellationToken)
    {
        var bookedBefore = at - SendWithin;
        var handedOver = at - ReceiveWithin;
        return db.Database.ExecuteSqlInterpolatedAsync($"""
            create temp table late_now on commit drop as
            select o.id as order_id, v.reason
            from orders o
            cross join lateral (values
              ('no_driver', (o.status = 'dispatched' and not exists (
                 select 1 from stops s where s.order_id = o.id and s.type = 'pickup' and s.status not in ('failed', 'cancelled')))
                 or (o.status = 'picked_up' and not exists (
                 select 1 from stops s where s.order_id = o.id and s.type = 'laundry_dropoff' and s.status not in ('failed', 'cancelled')))
                 or (o.status = 'ready' and not exists (
                 select 1 from stops s where s.order_id = o.id and s.type = 'delivery' and s.status not in ('failed', 'cancelled')))),
              ('not_collected', o.status in ('dispatched', 'pickup_en_route') and o.pickup_to < {at}),
              ('not_dispatched', o.status = 'placed' and o.placed_at < {bookedBefore} and exists (
                 select 1 from slots w where w.id = o.slot_id and w.bookable_until < {bookedBefore}) and not exists (
                 select 1 from order_events e where e.order_id = o.id and e.type = 'changed' and e.created_at >= {bookedBefore})),
              ('not_received', o.status = 'picked_up' and exists (
                 select 1 from stops s
                 where s.order_id = o.id and s.type = 'laundry_dropoff' and s.status = 'handed_over' and s.finished_at < {handedOver})),
              ('not_ready', o.status not in ('ready', 'out_for_delivery') and o.laundry_due_at < {at}),
              ('not_returned', o.return_due_at < {at})
            ) as v (reason, late)
            where v.late and o.status not in ('delivered', 'cancelled') and ({orderId}::uuid is null or o.id = {orderId}::uuid)
            """, cancellationToken);
    }

    /// <summary>One that another transaction is changing is left for the next check.</summary>
    private static Task CloseAsync(ThiyabiDb db, Guid? orderId, DateTime at, CancellationToken cancellationToken) =>
        db.Database.ExecuteSqlInterpolatedAsync($"""
            update issues set status = 'resolved', resolution = 'none', closed_at = {at}
            where id in (
              select i.id from issues i
              where i.source = 'system' and i.type = 'late' and i.status = 'open' and ({orderId}::uuid is null or i.order_id = {orderId}::uuid)
                and not exists (select 1 from late_now l where l.order_id = i.order_id and l.reason = i.description)
              for update skip locked)
            """, cancellationToken);
}

/// <summary>Every five minutes, in the worker. A failure is logged and the next run tries again.</summary>
public sealed class LateAlertsJob(IServiceScopeFactory scopes, TimeProvider time, ILogger<LateAlertsJob> logger) : BackgroundService
{
    private static readonly TimeSpan Every = TimeSpan.FromMinutes(5);

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(Every, time);
        do
        {
            try
            {
                await using var scope = scopes.CreateAsyncScope();
                var opened = await LateAlerts.CheckAsync(scope.ServiceProvider.GetRequiredService<ThiyabiDb>(), time.GetUtcNow(), stoppingToken);
                if (opened > 0)
                {
                    logger.LogWarning("{Count} orders are late", opened);
                }
            }
            catch (Exception e) when (!stoppingToken.IsCancellationRequested)
            {
                logger.LogError(e, "Late orders were not checked");
            }
        }
        while (await timer.WaitForNextTickAsync(stoppingToken));
    }
}
