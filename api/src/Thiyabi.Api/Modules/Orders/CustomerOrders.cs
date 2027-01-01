using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Modules.Catalog;
using Thiyabi.Api.Modules.Customers;
using Thiyabi.Api.Modules.Finance;
using Thiyabi.Api.Modules.Public;
using Thiyabi.Api.Modules.Settings;
using Thiyabi.Api.Modules.Slots;
using Thiyabi.Domain;
using Row = Thiyabi.Api.Infrastructure.Database.Entities.Order;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>Contract: TimelineStep. State is done, current or next.</summary>
public sealed record TimelineStep(string Step, string State, DateTime? At, DateTime? ExpectedBy);

/// <summary>Contract: CustomerOrder. Never the laundry, its price or the margin.</summary>
public sealed record CustomerOrder(
    Guid Id, string Code, string Status, bool OnHold, int Bags, bool SeparateWhites, bool LightStarch, Slot Pickup, DateTime ReturnBy,
    Address Address, Price? Price, List<TimelineStep> Timeline, string? PickupCode, string PaymentMethod, string PaymentStatus,
    List<string> Actions, DateTime PlacedAt, DateTime? DeliveredAt);

/// <summary>Contract: OrderSummary. Pieces and total are the count, else the customer's own estimate, else null.</summary>
public sealed record OrderSummary(
    Guid Id, string Code, string Status, int Bags, int? Pieces, int? Total, DateTime PlacedAt, DateTime ReturnBy);

/// <summary>Reads orders as their customer may see them.</summary>
public static class CustomerOrders
{
    /// <summary>Null when it does not exist or belongs to someone else: both answer not_found.</summary>
    public static async Task<CustomerOrder?> ReadAsync(
        ThiyabiDb db, Guid customerId, Guid orderId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var order = await db.Orders.AsNoTracking()
            .Include(o => o.OrderItems).ThenInclude(i => i.Category)
            .Include(o => o.Slot)
            .Include(o => o.Zone)
            .SingleOrDefaultAsync(o => o.Id == orderId && o.CustomerId == customerId, cancellationToken);
        if (order is null)
        {
            return null;
        }

        return new CustomerOrder(
            order.Id, order.Code!, order.Status, order.OnHold, order.DeclaredBags, order.SeparateWhites, order.LightStarch,
            new Slot(order.SlotId, order.PickupFrom, order.PickupTo, SlotEndpoints.StateOf(order.Slot, now), order.ReturnDueAt),
            order.ReturnDueAt,
            await AddressOf(db, order, cancellationToken),
            PriceOf(order),
            TimelineOf(order),
            order.Status is OrderStatus.Placed or OrderStatus.Dispatched or OrderStatus.PickupEnRoute ? order.PickupCode : null,
            order.PaymentMethod, order.PaymentStatus,
            ActionsOf(order, await SettingValues.LoadAsync(db, cancellationToken), now),
            order.PlacedAt, order.DeliveredAt);
    }

    /// <summary>
    /// The order keeps a copy of the address. While the saved one still says the same, the app gets its id, to order again.
    /// Needs the order's Zone.
    /// </summary>
    internal static async Task<Address> AddressOf(ThiyabiDb db, Row order, CancellationToken cancellationToken)
    {
        var saved = await AddressEndpoints.Mine(db, order.CustomerId).AsNoTracking()
            .Where(a => a.ZoneId == order.ZoneId && a.Label == order.AddressLabel && a.Line == order.AddressLine)
            .Select(a => new { a.Id, a.Kind, a.IsDefault })
            .FirstOrDefaultAsync(cancellationToken);
        return new Address(
            saved?.Id ?? Guid.Empty, saved?.Kind ?? "other", order.AddressLabel,
            new Zone(order.Zone.Id, order.Zone.Code, new Name(order.Zone.NameAr, order.Zone.NameFr), order.Zone.IsOpen),
            order.AddressLine, order.DriverNote, new MapPoint(order.Location.Y, order.Location.X), saved?.IsDefault ?? false);
    }

    public static IQueryable<Row> Open(IQueryable<Row> orders) =>
        orders.Where(o => o.Status != OrderStatus.Delivered && o.Status != OrderStatus.Cancelled);

    public static IQueryable<OrderSummary> Summaries(IQueryable<Row> orders) =>
        orders.Select(o => new OrderSummary(
            o.Id, o.Code!, o.Status, o.DeclaredBags,
            o.OrderItems.Any(i => i.Kind == (o.CountedAt == null ? "estimate" : "counted"))
                ? o.OrderItems.Where(i => i.Kind == (o.CountedAt == null ? "estimate" : "counted")).Sum(i => i.Quantity)
                : null,
            o.Total ?? o.EstimatedTotal, o.PlacedAt, o.ReturnDueAt));

    /// <summary>The buttons of the app. Each one arrives with the operation behind it.</summary>
    private static List<string> ActionsOf(Row order, SettingValues settings, DateTimeOffset now)
    {
        var actions = new List<string>();
        if (OrderFlow.Allows(order.Status, OrderStatus.Cancelled, ActorKind.Customer, order.OnHold)) actions.Add("cancel");
        if (OrderFlow.AllowsChange(order.Status, ActorKind.Customer, order.OnHold)) actions.AddRange(["change_slot", "change_address"]);
        if (BankilyPayments.MayPay(order, settings, now)) actions.Add("pay_bankily");
        return actions;
    }

    /// <summary>What the laundry counted, else what the customer guessed, at the prices copied when it was placed. Null without either.</summary>
    internal static Price? PriceOf(Row order)
    {
        var kind = order.CountedAt is null ? "estimate" : "counted";
        var items = order.OrderItems.Where(i => i.Kind == kind).OrderBy(i => i.Category.Sort).ThenBy(i => i.Category.Code).ToList();
        if (items.Count == 0)
        {
            return null;
        }

        var price = PriceCalculator.Calculate(
            [.. items.Select(i => new PricedPieces(i.Quantity, i.CustomerUnitPrice, i.LaundryUnitPrice))],
            new DeliveryTerms(order.DeliveryFee, FreeFrom: null), order.Discount, order.Adjustment);
        return new Price(
            kind == "counted" ? "final" : "estimate",
            [.. items.Select(i => new PriceLine(
                new Name(i.Category.NameAr, i.Category.NameFr), i.Quantity, i.CustomerUnitPrice,
                PriceCalculator.Amount(i.Quantity, i.CustomerUnitPrice)))],
            price.Pieces, price.ItemsTotal, price.DeliveryFee, price.Discount, price.Adjustment, price.Total);
    }

    private static List<TimelineStep> TimelineOf(Row order)
    {
        (string Step, DateTime? At, DateTime? ExpectedBy)[] steps =
        [
            ("picked_up", order.PickedUpAt, order.PickupTo),
            ("counted", order.CountedAt, null),
            ("washing", order.ReadyAt, null), // washed when it is ready
            ("ready", order.ReadyAt, order.LaundryDueAt),
            ("delivered", order.DeliveredAt, order.ReturnDueAt),
        ];
        var done = order.Status switch
        {
            OrderStatus.PickedUp or OrderStatus.AtLaundry => 1,
            OrderStatus.Washing => 2,
            OrderStatus.Ready or OrderStatus.OutForDelivery => 4,
            OrderStatus.Delivered => 5,
            _ => 0,
        };
        return [.. steps.Select((s, i) =>
            i < done ? new TimelineStep(s.Step, "done", s.At, null)
            : new TimelineStep(s.Step, i == done && order.Status != OrderStatus.Cancelled ? "current" : "next", null, s.ExpectedBy))];
    }
}
