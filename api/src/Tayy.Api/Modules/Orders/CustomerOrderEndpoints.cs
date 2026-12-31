using System.Security.Claims;
using System.Security.Cryptography;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Tayy.Api.Infrastructure.Auth;
using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Infrastructure.Database.Entities;
using Tayy.Api.Infrastructure.Errors;
using Tayy.Api.Infrastructure.Idempotency;
using Tayy.Api.Modules.Catalog;
using Tayy.Api.Modules.Customers;
using Tayy.Api.Modules.Settings;
using Tayy.Api.Modules.Slots;
using Tayy.Domain;

namespace Tayy.Api.Modules.Orders;

/// <summary>Contract: OrderInput. Without a driver note the address's own is used; an empty one means none.</summary>
public sealed record OrderInput(
    Guid? SlotId, Guid? AddressId, int? Bags, List<ItemInput>? Estimate, bool? SeparateWhites, bool? LightStarch,
    string? DriverNote, string? Note, string? PaymentMethod);

/// <summary>createOrder and getOrder. Under /v1/customer, which only a customer token opens.</summary>
public static class CustomerOrderEndpoints
{
    private const int MostOpenOrders = 3;

    public static RouteGroupBuilder MapCustomerOrders(this RouteGroupBuilder customerApi)
    {
        customerApi.MapPost("/orders", CreateOrder).WithName("createOrder").WithIdempotency();
        customerApi.MapGet("/orders/{orderId:guid}", GetOrder).WithName("getOrder");
        return customerApi;
    }

    private static async Task<Results<Ok<CustomerOrder>, ProblemHttpResult>> GetOrder(
        Guid orderId, ClaimsPrincipal user, TayyDb db, TimeProvider time, CancellationToken cancellationToken) =>
        await CustomerOrders.ReadAsync(db, Sessions.UserId(user), orderId, time.GetUtcNow(), cancellationToken) is { } order
            ? TypedResults.Ok(order)
            : Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such order");

    /// <summary>docs/03-api.md, "Booking a pickup".</summary>
    private static async Task<Results<Created<CustomerOrder>, ProblemHttpResult>> CreateOrder(
        OrderInput body, ClaimsPrincipal user, TayyDb db, TimeProvider time, CancellationToken cancellationToken)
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

        // The last check, because it takes the place. Anything that fails after it gives the place back with the transaction.
        var place = await SlotWindows.TakePlaceAsync(db, body.SlotId!.Value, now, cancellationToken);
        if (place != PlaceResult.Taken)
        {
            return place == PlaceResult.Full
                ? Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.SlotFull, "Slot is full")
                : Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.SlotClosed, "Slot is closed");
        }

        var slot = await db.Slots.AsNoTracking().SingleAsync(s => s.Id == body.SlotId, cancellationToken);
        var customer = await db.Users.AsNoTracking().SingleAsync(u => u.Id == customerId, cancellationToken);
        var order = new Order
        {
            Id = Guid.CreateVersion7(now),
            CustomerId = customerId,
            Source = "app",
            DeclaredBags = body.Bags!.Value,
            SeparateWhites = body.SeparateWhites ?? false,
            LightStarch = body.LightStarch ?? false,
            CustomerNote = TextOrNull(body.Note),
            SlotId = slot.Id,
            PickupFrom = slot.StartsAt,
            PickupTo = slot.EndsAt,
            LaundryDueAt = slot.LaundryDueAt,
            ReturnDueAt = slot.ReturnDueAt,
            ContactName = customer.FullName,
            ContactPhone = customer.Phone!,
            ZoneId = address.ZoneId,
            AddressLabel = address.Label,
            AddressLine = address.Line,
            DriverNote = body.DriverNote is null ? address.DriverNote : TextOrNull(body.DriverNote),
            Location = address.Location,
            PriceVersionId = prices.VersionId.Value,
            EstimatedTotal = chosen.Count > 0 ? estimate.Total : null,
            DeliveryFee = estimate.DeliveryFee,
            PaymentMethod = body.PaymentMethod!,
            PaymentStatus = "unpaid",
            PickupCode = NewCode(),
            LaundryCode = NewCode(),
        };
        OrderMoves.Place(db, order, new Actor(ActorKind.Customer, customerId), now);
        db.OrderItems.AddRange(chosen.Select(c => new OrderItem
        {
            OrderId = order.Id,
            Kind = "estimate",
            CategoryId = c.Category.Id,
            Quantity = c.Quantity,
            CustomerUnitPrice = c.Category.CustomerPrice,
            LaundryUnitPrice = c.Category.LaundryPrice,
        }));
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        var created = await CustomerOrders.ReadAsync(db, customerId, order.Id, now, cancellationToken);
        return TypedResults.Created($"/v1/customer/orders/{order.Id}", created!);
    }

    private static string? TextOrNull(string? text) => string.IsNullOrWhiteSpace(text) ? null : text.Trim();

    private static string NewCode() => RandomNumberGenerator.GetInt32(10_000).ToString("D4", System.Globalization.CultureInfo.InvariantCulture);
}
