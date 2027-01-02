using System.Security.Claims;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Modules.Catalog;
using Thiyabi.Api.Modules.Customers;
using Thiyabi.Api.Modules.Finance;
using Thiyabi.Api.Modules.Partners;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Api.Modules.Slots;
using Thiyabi.Domain;
using Row = Thiyabi.Api.Infrastructure.Database.Entities.Order;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>Contract: AdminOrderRow. The total is the estimate until the laundry has counted.</summary>
public sealed record AdminOrderRow(
    Guid Id, string Code, string Customer, int Bags, string? Laundry, int? Total, bool TotalIsFinal, string Status, bool OnHold,
    string? LateReason, DateTime PlacedAt, DateTime PickupFrom, DateTime PickupTo)
{
    public bool Late => LateReason is not null;
}

/// <summary>Contract: Contact.</summary>
public sealed record Contact(string Name, string? Phone);

/// <summary>Contract: Payment.</summary>
public sealed record Payment(Guid Id, string Method, int Amount, string Status, string? Reference, string? FailureCode, DateTime CreatedAt);

/// <summary>Contract: Issue.</summary>
public sealed record Issue(
    Guid Id, long Number, string OrderCode, string Type, string Status, string? Resolution, int? RefundAmount, DateTime CreatedAt);

/// <summary>Contract: AdminOrder. Both prices and the margin: for the admin only.</summary>
public sealed record AdminOrder(
    Guid Id, string Code, string Status, bool OnHold, string Source, Contact Customer, Address Address, Slot Pickup, DateTime ReturnBy,
    DateTime LaundryDueAt, List<string> BagLetters, string? Driver, LaundryLoad? Laundry, Price? Price, int? LaundryCost, int? Margin,
    string PaymentStatus, List<Payment> Payments, List<Issue> Issues, string? PickupCode, List<string> Actions, string Version,
    string? LateReason, List<OrderProblem> Problems);

/// <summary>Contract: OrderProblem. An open problem with what was written: a known reason, a note, or both.</summary>
public sealed record OrderProblem(Guid Id, long Number, string Type, string Source, string? Reason, string? Note, int Photos, DateTime CreatedAt);

/// <summary>Contract: OrderEvent.</summary>
public sealed record OrderEvent(
    Guid Id, string Type, string? FromStatus, string? ToStatus, string Actor, string ActorKind, JsonElement Data, DateTime At);

/// <summary>Reads orders as the team sees them.</summary>
public static class AdminOrders
{
    /// <summary>
    /// Late is the rule of the late alerts (docs/03-api.md, "Background jobs"): not sent to a laundry one hour before the
    /// pickup, though the team had 15 minutes to do it, with no driver any more after a stop that failed, not collected when the
    /// window ended, left at a laundry that does not say it has the bags, not ready when the laundry promised, or not back when the
    /// customer was promised. The reason is the one to act on first. Keep it equal to WhereAny and to LateAlerts.
    /// </summary>
    public static IQueryable<AdminOrderRow> Rows(IQueryable<Row> orders, DateTimeOffset now)
    {
        var at = now.UtcDateTime;
        var pickupSoon = at.AddHours(1);
        var bookedBefore = at - LateAlerts.SendWithin;
        var handedOver = at - LateAlerts.ReceiveWithin;
        return orders.Select(o => new AdminOrderRow(
            o.Id, o.Code!, o.ContactName, o.DeclaredBags, o.Laundry == null ? null : o.Laundry.NameFr,
            o.Total ?? o.EstimatedTotal, o.Total != null, o.Status, o.OnHold,
            o.Status == OrderStatus.Delivered || o.Status == OrderStatus.Cancelled ? null
                : (o.Status == OrderStatus.Dispatched && !o.Stops.Any(s => s.Type == StopType.Pickup && s.Status != "failed" && s.Status != "cancelled"))
                    || (o.Status == OrderStatus.PickedUp && !o.Stops.Any(s => s.Type == StopType.Dropoff && s.Status != "failed" && s.Status != "cancelled"))
                    || (o.Status == OrderStatus.Ready && !o.Stops.Any(s => s.Type == StopType.Delivery && s.Status != "failed" && s.Status != "cancelled")) ? "no_driver"
                : o.Status == OrderStatus.Placed && o.PickupFrom < pickupSoon && o.PlacedAt < bookedBefore
                    && !o.OrderEvents.Any(e => e.Type == "changed" && e.CreatedAt >= bookedBefore) ? "not_dispatched"
                : (o.Status == OrderStatus.Dispatched || o.Status == OrderStatus.PickupEnRoute) && o.PickupTo < at ? "not_collected"
                : o.Status == OrderStatus.PickedUp
                    && o.Stops.Any(s => s.Type == StopType.Dropoff && s.Status == "handed_over" && s.FinishedAt < handedOver) ? "not_received"
                : o.LaundryDueAt < at && o.Status != OrderStatus.Ready && o.Status != OrderStatus.OutForDelivery ? "not_ready"
                : o.ReturnDueAt < at ? "not_returned" : null,
            o.PlacedAt, o.PickupFrom, o.PickupTo));
    }

    /// <summary>Orders in one of these states; on_hold and late count as states here.</summary>
    public static IQueryable<Row> WhereAny(IQueryable<Row> orders, List<string> states, DateTimeOffset now)
    {
        var at = now.UtcDateTime;
        var pickupSoon = at.AddHours(1);
        var bookedBefore = at - LateAlerts.SendWithin;
        var handedOver = at - LateAlerts.ReceiveWithin;
        var onHold = states.Contains("on_hold");
        var late = states.Contains("late");
        return orders.Where(o => states.Contains(o.Status)
            || (onHold && o.OnHold)
            || (late && o.Status != OrderStatus.Delivered && o.Status != OrderStatus.Cancelled
                && (o.ReturnDueAt < at
                    || (o.Status == OrderStatus.Dispatched && !o.Stops.Any(s => s.Type == StopType.Pickup && s.Status != "failed" && s.Status != "cancelled"))
                    || (o.Status == OrderStatus.PickedUp && !o.Stops.Any(s => s.Type == StopType.Dropoff && s.Status != "failed" && s.Status != "cancelled"))
                    || (o.Status == OrderStatus.Ready && !o.Stops.Any(s => s.Type == StopType.Delivery && s.Status != "failed" && s.Status != "cancelled"))
                    || ((o.Status == OrderStatus.Dispatched || o.Status == OrderStatus.PickupEnRoute) && o.PickupTo < at)
                    || (o.Status == OrderStatus.Placed && o.PickupFrom < pickupSoon && o.PlacedAt < bookedBefore
                        && !o.OrderEvents.Any(e => e.Type == "changed" && e.CreatedAt >= bookedBefore))
                    || (o.Status == OrderStatus.PickedUp
                        && o.Stops.Any(s => s.Type == StopType.Dropoff && s.Status == "handed_over" && s.FinishedAt < handedOver))
                    || (o.LaundryDueAt < at && o.Status != OrderStatus.Ready && o.Status != OrderStatus.OutForDelivery))));
    }

    /// <summary>
    /// What If-Match compares: PostgreSQL changes xmin at every change of the row, whoever makes it. Null for no such order.
    /// </summary>
    public static async Task<string?> VersionAsync(ThiyabiDb db, Guid orderId, CancellationToken cancellationToken) =>
        (await db.Database.SqlQuery<string>($"""select xmin::text as "Value" from orders where id = {orderId}""")
            .ToListAsync(cancellationToken)).SingleOrDefault();

    public static async Task<AdminOrder?> ReadAsync(
        ThiyabiDb db, Guid orderId, ClaimsPrincipal user, DateTimeOffset now, CancellationToken cancellationToken)
    {
        // The version first: if someone changes the order between the two reads, it is already old and the next change is refused.
        var version = await VersionAsync(db, orderId, cancellationToken);
        var order = await db.Orders.AsNoTracking().AsSplitQuery()
            .Include(o => o.OrderItems).ThenInclude(i => i.Category)
            .Include(o => o.Slot)
            .Include(o => o.Zone)
            .Include(o => o.OrderBags)
            .Include(o => o.Payments).ThenInclude(p => p.BankilyAttempts)
            .Include(o => o.Issues)
            .Include(o => o.Stops).ThenInclude(s => s.Driver).ThenInclude(d => d.User)
            .SingleOrDefaultAsync(o => o.Id == orderId, cancellationToken);
        if (version is null || order is null)
        {
            return null;
        }

        var late = (await Rows(db.Orders.Where(o => o.Id == orderId), now).SingleAsync(cancellationToken)).LateReason;

        // The driver who has it now, or had it last.
        var stops = order.Stops.Where(s => s.Status is not ("failed" or "cancelled")).OrderBy(s => s.Day).ThenBy(s => s.Position).ToList();
        var driver = (stops.FirstOrDefault(s => s.Status != "done") ?? stops.LastOrDefault())?.Driver.User.FullName;
        var laundry = order.LaundryId is { } laundryId
            ? await LaundryLoads.OneAsync(db, laundryId, cancellationToken)
            : null;
        var price = CustomerOrders.PriceOf(order);
        var laundryCost = order.LaundryCost ?? EstimatedCost(order);

        return new AdminOrder(
            order.Id, order.Code!, order.Status, order.OnHold, order.Source, new Contact(order.ContactName, order.ContactPhone),
            await CustomerOrders.AddressOf(db, order, cancellationToken),
            new Slot(order.SlotId, order.PickupFrom, order.PickupTo, SlotEndpoints.StateOf(order.Slot, now), order.ReturnDueAt),
            order.ReturnDueAt, order.LaundryDueAt,
            [.. order.OrderBags.Select(b => b.Letter.ToString()).Order(StringComparer.Ordinal)],
            driver, laundry, price, laundryCost, price?.Total - laundryCost, order.PaymentStatus,
            [.. order.Payments.OrderBy(p => p.CreatedAt).Select(p => new Payment(
                p.Id, p.Method, p.Amount, p.Status, p.ProviderReference, p.BankilyAttempts.FirstOrDefault(a => a.Status == "failed")?.ErrorCode, p.CreatedAt))],
            [.. order.Issues.OrderBy(i => i.CreatedAt).Select(i => new Issue(
                i.Id, i.Number, order.Code!, i.Type, i.Status, i.Resolution, i.RefundAmount, i.CreatedAt))],
            CodeFor(order, user), ActionsOf(order, user), version, late, await OrderIssues.OpenAsync(db, orderId, cancellationToken));
    }

    /// <summary>Before pickup, support may cancel; once the driver is on the way, only those who may cancel any order.</summary>
    public static bool MayCancel(ClaimsPrincipal user, string status) =>
        user.HasClaim("permission", Permissions.OrdersCancel)
        || (status != OrderStatus.PickupEnRoute && user.HasClaim("permission", Permissions.OrdersCancelBeforePickup));

    /// <summary>What the laundry should receive, from the customer's own estimate. Null without one.</summary>
    private static int? EstimatedCost(Row order)
    {
        var items = order.OrderItems.Where(i => i.Kind == "estimate").ToList();
        return items.Count == 0 ? null : items.Sum(i => PriceCalculator.Amount(i.Quantity, i.LaundryUnitPrice));
    }

    /// <summary>
    /// The pickup code, until the bags are collected, for whoever may take an order by phone: a customer without the app
    /// has no other way to know it.
    /// </summary>
    private static string? CodeFor(Row order, ClaimsPrincipal user) =>
        order.Status is OrderStatus.Placed or OrderStatus.Dispatched or OrderStatus.PickupEnRoute
        && user.HasClaim("permission", Permissions.OrdersCreate)
            ? order.PickupCode
            : null;

    /// <summary>The buttons of the panel: allowed by the state and by the person's role. Each arrives with its operation.</summary>
    private static List<string> ActionsOf(Row order, ClaimsPrincipal user) =>
        [
            .. DispatchEndpoints.MayDispatch(order.Status, order.Stops) && user.HasClaim("permission", Permissions.OrdersDispatch)
                ? ["dispatch"] : Array.Empty<string>(),
            .. order.Status == OrderStatus.Ready && user.HasClaim("permission", Permissions.OrdersDispatch)
                && !order.Stops.Any(s => s.Type is StopType.Collect or StopType.Delivery && s.Status is "en_route" or "arrived")
                ? ["plan_delivery"] : Array.Empty<string>(),
            .. OrderFlow.AllowsChange(order.Status, ActorKind.Admin, order.OnHold) && user.HasClaim("permission", Permissions.OrdersCreate)
                ? ["edit"] : Array.Empty<string>(),
            .. OrderFlow.Allows(order.Status, OrderStatus.Cancelled, ActorKind.Admin, order.OnHold) && MayCancel(user, order.Status)
                ? ["cancel"] : Array.Empty<string>(),
            .. CorrectionEndpoints.Allowed(order.Status) && user.HasClaim("permission", Permissions.OrdersCorrect)
                ? ["correct"] : Array.Empty<string>(),
            .. PaymentEndpoints.MayAdjust(order) && user.HasClaim("permission", Permissions.OrdersAdjustPrice)
                ? ["adjust_price"] : Array.Empty<string>(),
            .. (order.OnHold || order.Issues.Any(OrderIssues.IsOpen)) && user.HasClaim("permission", Permissions.OrdersDispatch)
                ? ["release"] : Array.Empty<string>(),
            .. order.Payments.Any(p => p.Status == "confirmed") && user.HasClaim("permission", Permissions.FinanceConfirm)
                ? ["refund"] : Array.Empty<string>(),
        ];
}
