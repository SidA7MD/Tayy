using Microsoft.EntityFrameworkCore;
using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Modules.Settings;

namespace Tayy.Api.Modules.Partners;

/// <summary>Contract: LaundryLoad. Pieces it has to wash now, against the pieces it can wash in a day.</summary>
public sealed record LaundryLoad(Guid Id, string Name, int Load, int Capacity, bool AcceptingJobs);

public static class LaundryLoads
{
    internal sealed record Pieces(Guid LaundryId, int Load);

    /// <summary>
    /// Counts what was sent to each laundry and is not ready yet: the pieces counted, else the customer's estimate,
    /// else 10 pieces a bag (setting averagePiecesPerBag).
    /// </summary>
    public static async Task<List<LaundryLoad>> ReadAsync(TayyDb db, List<Guid> laundryIds, CancellationToken cancellationToken)
    {
        var perBag = (await SettingValues.LoadAsync(db, cancellationToken)).Read("averagePiecesPerBag", 10);
        var loads = (await db.Database.SqlQuery<Pieces>($"""
            select o.laundry_id as "LaundryId",
                   sum(coalesce((select sum(i.quantity) from order_items i
                                 where i.order_id = o.id and i.kind = case when o.counted_at is null then 'estimate' else 'counted' end),
                                o.declared_bags * {perBag}))::int as "Load"
            from orders o
            where o.laundry_id = any({laundryIds}) and o.status in ('dispatched', 'pickup_en_route', 'picked_up', 'at_laundry', 'washing')
            group by o.laundry_id
            """).ToListAsync(cancellationToken)).ToDictionary(p => p.LaundryId, p => p.Load);
        var laundries = await db.Laundries.AsNoTracking().Where(l => laundryIds.Contains(l.Id)).OrderBy(l => l.NameFr).ToListAsync(cancellationToken);
        return [.. laundries.Select(l => new LaundryLoad(l.Id, l.NameFr, loads.GetValueOrDefault(l.Id), l.DailyCapacityPieces, l.AcceptingJobs))];
    }
}
