using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Modules.Settings;

namespace Thiyabi.Api.Modules.Partners;

/// <summary>Contract: LaundryLoad. Pieces it has to wash now, against the pieces it can wash in a day.</summary>
public sealed record LaundryLoad(Guid Id, string Name, int Load, int Capacity, bool AcceptingJobs);

public static class LaundryLoads
{
    private const int DefaultPiecesPerBag = 10;

    internal sealed record Pieces(Guid LaundryId, int Load);

    /// <summary>
    /// Every partner, best place for this many more pieces first: open to new jobs, then with room, then the least busy.
    /// The order itself is left out of the load, so the numbers do not change once it is sent.
    /// </summary>
    public static async Task<List<LaundryLoad>> BestFirstAsync(ThiyabiDb db, Guid exceptOrder, int morePieces, CancellationToken cancellationToken) =>
    [
        .. (await ReadAsync(db, db.Laundries.Where(l => l.Status != "ended"), exceptOrder, cancellationToken))
            .OrderByDescending(l => l.AcceptingJobs)
            .ThenByDescending(l => l.Load + morePieces <= l.Capacity)
            .ThenBy(l => (double)l.Load / l.Capacity)
            .ThenBy(l => l.Name, StringComparer.Ordinal),
    ];

    public static async Task<LaundryLoad> OneAsync(ThiyabiDb db, Guid laundryId, CancellationToken cancellationToken) =>
        (await ReadAsync(db, db.Laundries.Where(l => l.Id == laundryId), exceptOrder: null, cancellationToken)).Single();

    public static async Task<Dictionary<Guid, int>> AllAsync(ThiyabiDb db, CancellationToken cancellationToken) =>
        (await ReadAsync(db, db.Laundries, exceptOrder: null, cancellationToken)).ToDictionary(l => l.Id, l => l.Load);

    private static async Task<List<LaundryLoad>> ReadAsync(
        ThiyabiDb db, IQueryable<Laundry> which, Guid? exceptOrder, CancellationToken cancellationToken)
    {
        var perBag = await PerBagAsync(db, cancellationToken);
        var loads = (await db.Database.SqlQuery<Pieces>($"""
            select o.laundry_id as "LaundryId",
                   sum(coalesce((select sum(i.quantity) from order_items i
                                 where i.order_id = o.id and i.kind = case when o.counted_at is null then 'estimate' else 'counted' end),
                                o.declared_bags * {perBag}))::int as "Load"
            from orders o
            where o.laundry_id is not null and o.status in ('dispatched', 'pickup_en_route', 'picked_up', 'at_laundry', 'washing')
              and o.id is distinct from {exceptOrder}::uuid
            group by o.laundry_id
            """).ToListAsync(cancellationToken)).ToDictionary(p => p.LaundryId, p => p.Load);
        var laundries = await which.AsNoTracking().ToListAsync(cancellationToken);
        return [.. laundries.Select(l => new LaundryLoad(
            l.Id, l.NameFr, loads.GetValueOrDefault(l.Id), l.DailyCapacityPieces, l.AcceptingJobs && l.Status == "active"))];
    }

    /// <summary>What one order brings: the pieces counted, else the customer's estimate, else the average of its bags.</summary>
    public static async Task<int> ExpectedAsync(ThiyabiDb db, Guid orderId, CancellationToken cancellationToken)
    {
        var order = await db.Orders.AsNoTracking().Where(o => o.Id == orderId)
            .Select(o => new
            {
                o.DeclaredBags,
                Pieces = o.OrderItems.Where(i => i.Kind == (o.CountedAt == null ? "estimate" : "counted")).Sum(i => i.Quantity),
            })
            .SingleAsync(cancellationToken);
        return order.Pieces > 0 ? order.Pieces : order.DeclaredBags * await PerBagAsync(db, cancellationToken);
    }

    private static async Task<int> PerBagAsync(ThiyabiDb db, CancellationToken cancellationToken) =>
        (await SettingValues.LoadAsync(db, cancellationToken)).Read("averagePiecesPerBag", DefaultPiecesPerBag);
}
