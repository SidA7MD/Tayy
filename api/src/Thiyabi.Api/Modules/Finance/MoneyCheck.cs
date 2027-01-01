using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;

namespace Thiyabi.Api.Modules.Finance;

/// <summary>
/// "Check the money" (docs/03-api.md, "Background jobs"): the ledger adds up to zero and says the same as the orders, the
/// payments, the handovers and the payouts. Each answer is a sentence for whoever must look.
/// </summary>
public static class MoneyCheck
{
    public static Task<List<string>> RunAsync(ThiyabiDb db, CancellationToken cancellationToken) =>
        db.Database.SqlQuery<string>($"""
            select problem as "Value" from (
              select 'the ledger adds up to ' || sum(amount) as problem from ledger_lines having sum(amount) <> 0
              union all
              select o.code || ' was delivered for ' || o.total || ' and the ledger says ' || coalesce(w.revenue, 0)
              from orders o
              left join lateral (
                select -sum(l.amount) as revenue
                from ledger_entries e join ledger_lines l on l.entry_id = e.id join ledger_accounts a on a.id = l.account_id
                where e.order_id = o.id and a.code = 'revenue'
              ) w on true
              where o.status = 'delivered' and o.total <> coalesce(w.revenue, 0)
              union all
              select o.code || ' has a confirmed payment of ' || p.amount || ' that is not in the ledger'
              from payments p join orders o on o.id = p.order_id
              where p.status in ('confirmed', 'refunded') and not exists (select 1 from ledger_entries e where e.type = 'payment' and e.source_id = p.id)
              union all
              select 'handover ' || h.id || ' was counted and is not in the ledger'
              from cash_handovers h
              where h.status = 'confirmed' and not exists (select 1 from ledger_entries e where e.type = 'cash_handover' and e.source_id = h.id)
              union all
              select 'payout ' || p.id || ' is ' || p.amount || ' and its orders add up to ' || coalesce(sum(o.amount), 0)
              from payouts p left join payout_orders o on o.payout_id = p.id
              group by p.id having p.amount <> coalesce(sum(o.amount), 0)
              union all
              select 'payout ' || p.id || ' was paid and is not in the ledger'
              from payouts p
              where p.status = 'paid' and not exists (select 1 from ledger_entries e where e.type = 'payout' and e.source_id = p.id)
            ) x
            """).ToListAsync(cancellationToken);
}

/// <summary>Every night at four, in the worker. Anything it finds is an error in the log, which wakes you.</summary>
public sealed class MoneyCheckJob(IServiceScopeFactory scopes, TimeProvider time, ILogger<MoneyCheckJob> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        while (!stoppingToken.IsCancellationRequested)
        {
            var now = time.GetUtcNow();
            var next = new DateTimeOffset(now.UtcDateTime.Date.AddHours(4), TimeSpan.Zero);
            await Task.Delay((next > now ? next : next.AddDays(1)) - now, time, stoppingToken);
            try
            {
                await using var scope = scopes.CreateAsyncScope();
                foreach (var problem in await MoneyCheck.RunAsync(scope.ServiceProvider.GetRequiredService<ThiyabiDb>(), stoppingToken))
                {
                    logger.LogError("The money does not add up: {Problem}", problem);
                }
            }
            catch (Exception e) when (!stoppingToken.IsCancellationRequested)
            {
                logger.LogError(e, "The money was not checked");
            }
        }
    }
}
