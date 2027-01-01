using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Catalog;
using Thiyabi.Api.Modules.Customers;
using Thiyabi.Api.Modules.Settings;
using Thiyabi.Api.Modules.SignIn;
using Thiyabi.Api.Modules.Slots;
using Thiyabi.Domain;
using AddressRow = Thiyabi.Api.Infrastructure.Database.Entities.Address;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>Contract: AdminOrderInput.</summary>
public sealed record AdminOrderInput(
    string? CustomerName, string? CustomerPhone, AddressInput? Address, Guid? SlotId, int? Bags, List<ItemInput>? Estimate,
    bool? SeparateWhites, bool? LightStarch, string? PaymentMethod);

/// <summary>createAdminOrder: someone calls or writes on WhatsApp, and the team books for them.</summary>
public static class PhoneOrders
{
    /// <summary>
    /// The limits that protect the app (booking open, three open orders, the minimum) are for the team to judge here.
    /// The places of a window are not: the drivers are the same.
    /// </summary>
    internal static async Task<Results<Created<AdminOrder>, ProblemHttpResult>> CreateOrder(
        AdminOrderInput body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var now = time.GetUtcNow();
        var name = body.CustomerName?.Trim();
        var phone = body.CustomerPhone?.Trim();
        var settings = await SettingValues.LoadAsync(db, cancellationToken);
        var prices = await PriceList.InForceAsync(db, now, cancellationToken);

        var errors = new Dictionary<string, string[]>();
        if (name?.Length is not (>= 1 and <= 120)) errors["customerName"] = ["length:1-120"];
        if (phone is null || !CodeEndpoints.Phone().IsMatch(phone)) errors["customerPhone"] = ["mauritanian_phone"];
        if (body.SlotId is null) errors["slotId"] = ["required"];
        if (body.Bags is not (>= 1 and <= 20)) errors["bags"] = ["between:1-20"];
        if (body.PaymentMethod is not ("cash" or "bankily")) errors["paymentMethod"] = ["one_of:cash,bankily"];
        if (prices.VersionId is null) errors["estimate"] = ["no_price_list"];
        else if (body.Estimate is not null && prices.Check(body.Estimate) is { } wrong) errors["estimate"] = [wrong];
        if (body.Address is null)
        {
            errors["address"] = ["required"];
        }
        else
        {
            foreach (var (field, codes) in await AddressEndpoints.ErrorsOf(body.Address, db, cancellationToken))
            {
                errors["address." + field] = codes;
            }
        }

        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        if (!await db.Zones.AnyAsync(z => z.Id == body.Address!.ZoneId && z.IsOpen, cancellationToken))
        {
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.ZoneClosed, "The district is closed");
        }

        if (!await AddressEndpoints.IsInside(body.Address!, db, cancellationToken))
        {
            return Invalid(new() { ["address.location"] = ["outside_zone"] });
        }

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var customerId = await CustomerOf(db, name!, phone!, now, cancellationToken);
        if (!await AddressEndpoints.LockCustomer(db, customerId, cancellationToken))
        {
            return Invalid(new() { ["customerPhone"] = ["blocked"] });
        }

        var address = new AddressRow { Id = Guid.CreateVersion7(now), CustomerId = customerId, CreatedAt = now.UtcDateTime };
        AddressEndpoints.Fill(address, body.Address!);
        var pieces = prices.Choose(body.Estimate ?? []);
        var estimate = PriceCalculator.Calculate(
            [.. pieces.Select(p => new PricedPieces(p.Quantity, p.Category.CustomerPrice, p.Category.LaundryPrice))], settings.Delivery);

        var (place, order) = await OrderBooking.PlaceAsync(db, new Booking(
            "phone", new Actor(ActorKind.Admin, Sessions.UserId(user)), customerId, name!, phone!, address, address.DriverNote,
            body.SlotId!.Value, body.Bags!.Value, body.SeparateWhites ?? false, body.LightStarch ?? false, CustomerNote: null,
            body.PaymentMethod!, prices.VersionId!.Value, pieces, estimate), now, cancellationToken);
        if (order is null)
        {
            return place == PlaceResult.Full
                ? Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.SlotFull, "Slot is full")
                : Invalid(new() { ["slotId"] = ["closed"] });
        }

        await Remember(db, address, cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Created($"/v1/admin/orders/{order.Id}", await AdminOrders.ReadAsync(db, order.Id, user, now, cancellationToken));
    }

    /// <summary>
    /// The customer with this phone, or a new one. A new one has no profile: only they can accept the terms, when they
    /// sign up in the app. A known customer keeps the name they chose; the order carries the one given on the phone.
    /// </summary>
    private static async Task<Guid> CustomerOf(ThiyabiDb db, string name, string phone, DateTimeOffset now, CancellationToken cancellationToken)
    {
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            insert into users (id, kind, full_name, phone, locale, created_at, updated_at)
            values ({Guid.CreateVersion7(now)}, 'customer', {name}, {phone}, 'ar', {now}, {now})
            on conflict (kind, phone) where status <> 'deleted' do nothing
            """, cancellationToken);
        return await db.Users.Where(u => u.Kind == "customer" && u.Phone == phone && u.Status != "deleted")
            .Select(u => u.Id).SingleAsync(cancellationToken);
    }

    /// <summary>Saved for the next order, unless the customer has the same one already: theirs is not rewritten.</summary>
    private static async Task Remember(ThiyabiDb db, AddressRow address, CancellationToken cancellationToken)
    {
        var saved = await AddressEndpoints.Mine(db, address.CustomerId)
            .Select(a => new { a.ZoneId, a.Label, a.Line }).ToListAsync(cancellationToken);
        if (saved.Any(a => a.ZoneId == address.ZoneId && a.Label == address.Label && a.Line == address.Line))
        {
            return;
        }

        address.IsDefault = saved.Count == 0;
        db.Addresses.Add(address);
        await db.SaveChangesAsync(cancellationToken);
    }

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
}
