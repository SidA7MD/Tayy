using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Api.Modules.Catalog;
using Thiyabi.Api.Modules.Customers;
using Thiyabi.Api.Modules.Evening;
using Thiyabi.Api.Modules.Settings;
using Thiyabi.Api.Modules.Slots;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>Contract: OrderInput. Without a driver note the address's own is used; an empty one means none.</summary>
public sealed record OrderInput(
    Guid? SlotId, Guid? AddressId, int? Bags, List<ItemInput>? Estimate, bool? SeparateWhites, bool? LightStarch,
    string? DriverNote, string? Note, string? PaymentMethod);

/// <summary>Contract: OrderSummaryPage.</summary>
public sealed record OrderSummaryPage(List<OrderSummary> Items, string? NextCursor);

/// <summary>Contract: Reason.</summary>
public sealed record ReasonInput(string? Reason, string? Note)
{
    public ProblemHttpResult? Check()
    {
        var errors = new Dictionary<string, string[]>();
        if (Reason?.Trim().Length is not (>= 1 and <= 300)) errors["reason"] = ["length:1-300"];
        if (Note?.Trim().Length > 300) errors["note"] = ["length:0-300"];
        return errors.Count == 0
            ? null
            : Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
    }
}

/// <summary>createOrder, listOrders, getOrder, changeOrder and cancelOrder. Under /v1/customer, which only a customer token opens.</summary>
public static class CustomerOrderEndpoints
{
    private const int MostOpenOrders = 3;

    public static RouteGroupBuilder MapCustomerOrders(this RouteGroupBuilder customerApi)
    {
        customerApi.MapPost("/orders", CreateOrder).WithName("createOrder").WithIdempotency();
        customerApi.MapGet("/orders", ListOrders).WithName("listOrders");
        customerApi.MapGet("/orders/{orderId:guid}", GetOrder).WithName("getOrder");
        customerApi.MapPatch("/orders/{orderId:guid}", ChangeOrder).WithName("changeOrder");
        customerApi.MapPost("/orders/{orderId:guid}/cancel", CancelOrder).WithName("cancelOrder").WithIdempotency();
        return customerApi;
    }

    private static async Task<Results<Ok<CustomerOrder>, ProblemHttpResult>> GetOrder(
        Guid orderId, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken) =>
        await CustomerOrders.ReadAsync(db, Sessions.UserId(user), orderId, time.GetUtcNow(), cancellationToken) is { } order
            ? TypedResults.Ok(order)
            : Missing();

    /// <summary>Newest first. The cursor is the number of the last order shown.</summary>
    private static async Task<Results<Ok<OrderSummaryPage>, ProblemHttpResult>> ListOrders(
        string? state, string? cursor, int? limit, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var before = long.MaxValue;
        var errors = new Dictionary<string, string[]>();
        if (state is not (null or "open" or "past")) errors["state"] = ["one_of:open,past"];
        if (limit is < 1 or > 100) errors["limit"] = ["between:1-100"];
        if (cursor is not null && !long.TryParse(cursor, System.Globalization.CultureInfo.InvariantCulture, out before)) errors["cursor"] = ["invalid"];
        if (errors.Count > 0)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
        }

        var customerId = Sessions.UserId(user);
        var orders = db.Orders.AsNoTracking().Where(o => o.CustomerId == customerId && o.Number < before);
        orders = state switch
        {
            "open" => CustomerOrders.Open(orders),
            "past" => orders.Where(o => o.Status == OrderStatus.Delivered || o.Status == OrderStatus.Cancelled),
            _ => orders,
        };
        var size = limit ?? 20;
        var items = await CustomerOrders.Summaries(orders.OrderByDescending(o => o.Number).Take(size + 1)).ToListAsync(cancellationToken);
        items = await CustomerOrders.WithArrivalsAsync(
            db, await SettingValues.LoadAsync(db, cancellationToken), items, time.GetUtcNow(), cancellationToken);
        if (items.Count <= size)
        {
            return TypedResults.Ok(new OrderSummaryPage(items, null));
        }

        items.RemoveAt(size); // it only told us there is more
        return TypedResults.Ok(new OrderSummaryPage(items, items[^1].Code["TY-".Length..]));
    }

    private static async Task<Results<Ok<CustomerOrder>, ProblemHttpResult>> CancelOrder(
        Guid orderId, ReasonInput body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (body.Check() is { } refusal)
        {
            return refusal;
        }

        var now = time.GetUtcNow();
        var customerId = Sessions.UserId(user);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var order = await OrderMoves.LockAsync(db, orderId, cancellationToken);
        if (order is null || order.CustomerId != customerId)
        {
            return Missing();
        }

        if (!await OrderMoves.TryCancelAsync(db, order, body.Reason!.Trim(), TextOrNull(body.Note), new Actor(ActorKind.Customer, customerId), now, cancellationToken))
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.OrderLocked, "Too late to cancel in the app");
        }

        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok((await CustomerOrders.ReadAsync(db, customerId, orderId, now, cancellationToken))!);
    }

    private static ProblemHttpResult Missing() =>
        Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such order");

    /// <summary>docs/03-api.md, "Booking a pickup".</summary>
    private static async Task<Results<Created<CustomerOrder>, ProblemHttpResult>> CreateOrder(
        OrderInput body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var now = time.GetUtcNow();
        var customerId = Sessions.UserId(user);
        var settings = await SettingValues.LoadAsync(db, cancellationToken);
        var prices = await PriceList.InForceAsync(db, now, cancellationToken);
        if (!settings.Read("bookingOpen", true) || prices.VersionId is null)
        {
            return Problems.Refuse(StatusCodes.Status503ServiceUnavailable, ErrorCodes.BookingClosed, "Booking is closed");
        }

        var address = await AddressEndpoints.Mine(db, customerId).AsNoTracking().Include(a => a.Zone)
            .SingleOrDefaultAsync(a => a.Id == body.AddressId, cancellationToken);
        var errors = new Dictionary<string, string[]>();
        if (body.SlotId is null) errors["slotId"] = ["required"];
        if (address is null) errors["addressId"] = ["unknown"];
        if (body.Bags is not (>= 1 and <= 20)) errors["bags"] = ["between:1-20"];
        if (body.PaymentMethod is not ("cash" or "bankily")) errors["paymentMethod"] = ["one_of:cash,bankily"];
        if (body.DriverNote?.Trim().Length > 200) errors["driverNote"] = ["length:0-200"];
        if (body.Note?.Trim().Length > 300) errors["note"] = ["length:0-300"];
        if (body.Estimate is not null && prices.Check(body.Estimate) is { } wrong) errors["estimate"] = [wrong];
        if (errors.Count > 0)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
        }

        if (!address!.Zone.IsOpen)
        {
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.ZoneClosed, "The district is closed");
        }

        var chosen = prices.Choose(body.Estimate ?? []);
        var estimate = PriceCalculator.Calculate(
            [.. chosen.Select(c => new PricedPieces(c.Quantity, c.Category.CustomerPrice, c.Category.LaundryPrice))], settings.Delivery);
        if (chosen.Count > 0 && estimate.ItemsTotal < settings.Read("minimumOrder", 0))
        {
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.BelowMinimum, "Below the minimum order");
        }

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        if (!await AddressEndpoints.LockCustomer(db, customerId, cancellationToken))
        {
            return Problems.Refuse(StatusCodes.Status401Unauthorized, ErrorCodes.Unauthenticated, "Account not active");
        }

        var open = await db.Orders.CountAsync(
            o => o.CustomerId == customerId && o.Status != OrderStatus.Delivered && o.Status != OrderStatus.Cancelled, cancellationToken);
        if (open >= MostOpenOrders)
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.TooManyOpenOrders, "Three orders are open already");
        }

        if (!await Bookings.MayBookAsync(db, settings, body.SlotId!.Value, now, cancellationToken))
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.SlotClosed, "Not open yet");
        }

        // The last check, because it takes the place. Anything that fails after it gives the place back with the transaction.
        var account = await db.Users.AsNoTracking().SingleAsync(u => u.Id == customerId, cancellationToken);
        var (place, order) = await OrderBooking.PlaceAsync(db, new Booking(
            "app", new Actor(ActorKind.Customer, customerId), customerId, account.FullName, account.Phone!, address,
            body.DriverNote is null ? address.DriverNote : TextOrNull(body.DriverNote), body.SlotId!.Value, body.Bags!.Value,
            body.SeparateWhites ?? false, body.LightStarch ?? false, TextOrNull(body.Note), body.PaymentMethod!,
            prices.VersionId.Value, chosen, estimate), now, cancellationToken);
        if (order is null)
        {
            return place == PlaceResult.Full
                ? Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.SlotFull, "Slot is full")
                : Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.SlotClosed, "Slot is closed");
        }

        await transaction.CommitAsync(cancellationToken);

        var created = await CustomerOrders.ReadAsync(db, customerId, order.Id, now, cancellationToken);
        return TypedResults.Created($"/v1/customer/orders/{order.Id}", created!);
    }

    /// <summary>Until the driver sets off.</summary>
    private static async Task<Results<Ok<CustomerOrder>, ProblemHttpResult>> ChangeOrder(
        Guid orderId, OrderChange body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var now = time.GetUtcNow();
        var customerId = Sessions.UserId(user);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var order = await OrderMoves.LockAsync(db, orderId, cancellationToken);
        if (order is null || order.CustomerId != customerId)
        {
            return Missing();
        }

        if (body.SlotId is { } slotId && slotId != order.SlotId
            && !await Bookings.MayBookAsync(db, await SettingValues.LoadAsync(db, cancellationToken), slotId, now, cancellationToken))
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.SlotClosed, "Not open yet");
        }

        var (errors, place) = await OrderChanges.ApplyAsync(db, order, body, new Actor(ActorKind.Customer, customerId), now, cancellationToken);
        if (errors is not null)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
        }

        switch (place)
        {
            case ChangeResult.Locked:
                return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.OrderLocked, "Too late to change it in the app");
            case ChangeResult.SlotFull:
                return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.SlotFull, "Slot is full");
            case ChangeResult.SlotClosed:
                return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.SlotClosed, "Slot is closed");
        }

        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok((await CustomerOrders.ReadAsync(db, customerId, orderId, now, cancellationToken))!);
    }

    private static string? TextOrNull(string? text) => string.IsNullOrWhiteSpace(text) ? null : text.Trim();
}
