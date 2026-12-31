using Tayy.Domain;
using Row = Tayy.Api.Infrastructure.Database.Entities.Order;

namespace Tayy.Api.Modules.Orders;

/// <summary>Contract: AdminOrderRow. The total is the estimate until the laundry has counted.</summary>
public sealed record AdminOrderRow(
    Guid Id, string Code, string Customer, int Bags, string? Laundry, int? Total, bool TotalIsFinal, string Status, bool OnHold,
    bool Late, DateTime PlacedAt);

/// <summary>Reads orders as the team sees them.</summary>
public static class AdminOrders
{
    /// <summary>
    /// Late is the rule of the late alerts (docs/03-api.md, "Background jobs"): not sent to a laundry one hour before the
    /// pickup, not ready when the laundry promised, or not back when the customer was promised.
    /// </summary>
    public static IQueryable<AdminOrderRow> Rows(IQueryable<Row> orders, DateTimeOffset now)
    {
        var at = now.UtcDateTime;
        var pickupSoon = at.AddHours(1);
        return orders.Select(o => new AdminOrderRow(
            o.Id, o.Code!, o.ContactName, o.DeclaredBags, o.Laundry == null ? null : o.Laundry.NameFr,
            o.Total ?? o.EstimatedTotal, o.Total != null, o.Status, o.OnHold,
            o.Status != OrderStatus.Delivered && o.Status != OrderStatus.Cancelled
                && (o.ReturnDueAt < at
                    || (o.Status == OrderStatus.Placed && o.PickupFrom < pickupSoon)
                    || (o.LaundryDueAt < at && o.Status != OrderStatus.Ready && o.Status != OrderStatus.OutForDelivery)),
            o.PlacedAt));
    }
}
