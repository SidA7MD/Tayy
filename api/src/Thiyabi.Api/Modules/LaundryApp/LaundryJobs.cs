using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Modules.Public;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.LaundryApp;

/// <summary>Contract: LaundryCategory. What the laundry is paid for one piece, and how many it counted.</summary>
public sealed record LaundryCategory(Guid Id, Name Name, int Price, int? Quantity);

/// <summary>Contract: LaundryJob. Never add the customer's name, phone, address or price to it.</summary>
public sealed record LaundryJob(
    Guid OrderId, string Code, string State, bool OnHold, List<string> BagLetters, bool SeparateWhites, bool LightStarch, DateTime DueAt,
    int? Pieces, int? Amount, string? CollectionCode, DateTime? CountEditableUntil, List<LaundryCategory> Categories);

/// <summary>What a laundry sees of the orders that were sent to it.</summary>
public static class LaundryJobs
{
    public const string Incoming = "incoming";
    public const string ToCount = "to_count";
    public const string Washing = "washing";
    public const string Ready = "ready";
    public const string Collected = "collected";

    /// <summary>After that, only the team changes a price.</summary>
    public static readonly TimeSpan Correctable = TimeSpan.FromMinutes(15);

    private const int MostCollected = 50;

    private static readonly List<string> Visible =
    [
        OrderStatus.Dispatched, OrderStatus.PickupEnRoute, OrderStatus.PickedUp, OrderStatus.AtLaundry, OrderStatus.Washing,
        OrderStatus.Ready,
    ];

    private static readonly List<string> Left = [OrderStatus.Ready, OrderStatus.OutForDelivery, OrderStatus.Delivered];

    /// <summary>The jobs of one state, or every open one. The earliest deadline first; those that left, the latest first.</summary>
    public static async Task<List<LaundryJob>> ListAsync(
        ThiyabiDb db, Guid laundryId, string? state, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var orders = db.Orders.Where(o => o.LaundryId == laundryId);
        orders = state == Collected
            ? orders.Where(o => Left.Contains(o.Status) && !o.OrderBags.Any(b => b.HeldBy == "laundry"))
                .OrderByDescending(o => o.OutAt).ThenByDescending(o => o.Number).Take(MostCollected)
            : orders.Where(o => Visible.Contains(o.Status)).OrderBy(o => o.LaundryDueAt).ThenBy(o => o.Number);
        var jobs = await ReadAsync(db, laundryId, orders, now, cancellationToken);
        return [.. jobs.Where(j => state is null ? j.State != Collected : j.State == state)];
    }

    /// <summary>Null when the order is not at this laundry, or not any more.</summary>
    public static async Task<LaundryJob?> OneAsync(
        ThiyabiDb db, Guid laundryId, Guid orderId, DateTimeOffset now, CancellationToken cancellationToken) =>
        (await ReadAsync(
            db, laundryId,
            db.Orders.Where(o => o.Id == orderId && o.LaundryId == laundryId && (Visible.Contains(o.Status) || Left.Contains(o.Status))),
            now, cancellationToken)).SingleOrDefault();

    private static async Task<List<LaundryJob>> ReadAsync(
        ThiyabiDb db, Guid laundryId, IQueryable<Order> orders, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var rows = await orders.AsNoTracking()
            .Select(o => new
            {
                o.Id,
                o.Code,
                o.Status,
                o.OnHold,
                o.SeparateWhites,
                o.LightStarch,
                o.LaundryDueAt,
                o.CountedAt,
                o.LaundryCost,
                o.LaundryCode,
                o.PriceVersionId,
                Bags = o.OrderBags.Select(b => new { b.Letter, b.HeldBy }).ToList(),
                Counted = o.OrderItems.Where(i => i.Kind == "counted").Select(i => new { i.CategoryId, i.Quantity }).ToList(),
            })
            .ToListAsync(cancellationToken);

        // The prices copied on each order, or the laundry's own when its contract differs.
        var versions = rows.Select(r => r.PriceVersionId).Distinct().ToList();
        var standard = await db.Prices.AsNoTracking().Where(p => versions.Contains(p.PriceVersionId))
            .OrderBy(p => p.Category.Sort).ThenBy(p => p.Category.Code)
            .Select(p => new { p.PriceVersionId, p.CategoryId, p.Category.NameAr, p.Category.NameFr, p.Category.IsActive, p.LaundryPrice })
            .ToListAsync(cancellationToken);
        var own = await db.LaundryPrices.AsNoTracking()
            .Where(p => p.LaundryId == laundryId && versions.Contains(p.PriceVersionId))
            .ToDictionaryAsync(p => (p.PriceVersionId, p.CategoryId), p => p.LaundryPrice1, cancellationToken);

        return
        [
            .. rows.Select(row =>
            {
                var state = StateOf(row.Status, row.Bags.Any(b => b.HeldBy == "laundry"));
                var counted = row.Counted.ToDictionary(i => i.CategoryId, i => i.Quantity);
                var until = row.CountedAt + Correctable;
                return new LaundryJob(
                    row.Id, row.Code!, state, row.OnHold,
                    [.. row.Bags.Select(b => b.Letter.ToString()).Order(StringComparer.Ordinal)],
                    row.SeparateWhites, row.LightStarch, row.LaundryDueAt,
                    counted.Count == 0 ? null : counted.Values.Sum(), row.LaundryCost,
                    state == Ready ? row.LaundryCode : null,
                    state == Washing && until > now.UtcDateTime ? until : null,
                    [
                        .. standard
                            .Where(p => p.PriceVersionId == row.PriceVersionId && (p.IsActive || counted.ContainsKey(p.CategoryId)))
                            .Select(p => new LaundryCategory(
                                p.CategoryId, new Name(p.NameAr, p.NameFr),
                                own.GetValueOrDefault((p.PriceVersionId, p.CategoryId), p.LaundryPrice),
                                counted.Count == 0 ? null : counted.GetValueOrDefault(p.CategoryId))),
                    ]);
            }),
        ];
    }

    /// <summary>After a delivery that failed, an order is ready again, but its bags wait at the office: they have left.</summary>
    private static string StateOf(string status, bool bagsHere) => status switch
    {
        OrderStatus.AtLaundry => ToCount,
        OrderStatus.Washing => Washing,
        OrderStatus.Ready when bagsHere => Ready,
        OrderStatus.Ready or OrderStatus.OutForDelivery or OrderStatus.Delivered => Collected,
        _ => Incoming,
    };
}
