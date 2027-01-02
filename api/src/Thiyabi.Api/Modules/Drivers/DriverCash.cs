using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;

namespace Thiyabi.Api.Modules.Drivers;

/// <summary>The cash each driver holds: the sum of their ledger account, never a stored number.</summary>
public static class DriverCash
{
    internal sealed record Balance(Guid DriverId, int Held);

    public static async Task<Dictionary<Guid, int>> AllAsync(ThiyabiDb db, CancellationToken cancellationToken) =>
        (await db.Database.SqlQuery<Balance>($"""
            select a.owner_id as "DriverId", sum(l.amount)::int as "Held"
            from ledger_accounts a join ledger_lines l on l.account_id = a.id
            where a.code like 'cash:driver:%' and a.owner_id is not null
            group by a.owner_id
            """).ToListAsync(cancellationToken)).ToDictionary(b => b.DriverId, b => b.Held);

    /// <summary>Everything the office has not counted yet.</summary>
    public static async Task<int> OfAsync(ThiyabiDb db, Guid driverId, CancellationToken cancellationToken)
    {
        var code = $"cash:driver:{driverId}";
        return (await db.Database.SqlQuery<int>($"""
            select coalesce(sum(l.amount), 0)::int as "Value"
            from ledger_accounts a join ledger_lines l on l.account_id = a.id where a.code = {code}
            """).ToListAsync(cancellationToken)).Single();
    }

    /// <summary>
    /// What he sees as his: while a handover waits for the office, only the cash he took after it. Without one it is all of it.
    /// </summary>
    public static async Task<int> ToHandOverAsync(ThiyabiDb db, Guid driverId, CancellationToken cancellationToken)
    {
        var code = $"cash:driver:{driverId}";
        return (await db.Database.SqlQuery<int>($"""
            select coalesce(sum(l.amount), 0)::int as "Value"
            from ledger_accounts a
            join ledger_lines l on l.account_id = a.id
            join ledger_entries e on e.id = l.entry_id
            left join cash_handovers h on h.driver_id = {driverId} and h.status = 'declared'
            where a.code = {code} and (h.id is null or (e.type <> 'cash_handover' and e.created_at > h.declared_at))
            """).ToListAsync(cancellationToken)).Single();
    }
}
