using System.Globalization;
using System.Security.Cryptography;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Modules.Catalog;
using Thiyabi.Api.Modules.Slots;
using Thiyabi.Domain;
using AddressRow = Thiyabi.Api.Infrastructure.Database.Entities.Address;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>A checked booking, from the app or by phone. Everything the order copies is in here.</summary>
public sealed record Booking(
    string Source, Actor By, Guid CustomerId, string ContactName, string ContactPhone, AddressRow Address, string? DriverNote,
    Guid SlotId, int Bags, bool SeparateWhites, bool LightStarch, string? CustomerNote, string PaymentMethod, Guid PriceVersionId,
    List<(PricedCategory Category, int Quantity)> Pieces, OrderPrice Estimate);

public static class OrderBooking
{
    /// <summary>
    /// Takes the place and writes the order with its first line of history, inside the caller's transaction.
    /// Without a place the order is null, and the result says why.
    /// </summary>
    public static async Task<(PlaceResult Place, Order? Order)> PlaceAsync(
        ThiyabiDb db, Booking booking, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var place = await SlotWindows.TakePlaceAsync(db, booking.SlotId, now, cancellationToken);
        if (place != PlaceResult.Taken)
        {
            return (place, null);
        }

        var slot = await db.Slots.AsNoTracking().SingleAsync(s => s.Id == booking.SlotId, cancellationToken);
        var order = new Order
        {
            Id = Guid.CreateVersion7(now),
            CustomerId = booking.CustomerId,
            Source = booking.Source,
            DeclaredBags = booking.Bags,
            SeparateWhites = booking.SeparateWhites,
            LightStarch = booking.LightStarch,
            CustomerNote = booking.CustomerNote,
            ContactName = booking.ContactName,
            ContactPhone = booking.ContactPhone,
            DriverNote = booking.DriverNote,
            PriceVersionId = booking.PriceVersionId,
            EstimatedTotal = booking.Pieces.Count > 0 ? booking.Estimate.Total : null,
            DeliveryFee = booking.Estimate.DeliveryFee,
            PaymentMethod = booking.PaymentMethod,
            PaymentStatus = "unpaid",
            PickupCode = NewCode(),
            LaundryCode = NewCode(),
        };
        CopySlot(order, slot);
        CopyAddress(order, booking.Address);
        OrderMoves.Place(db, order, booking.By, now);
        db.OrderItems.AddRange(booking.Pieces.Select(p => new OrderItem
        {
            OrderId = order.Id,
            Kind = "estimate",
            CategoryId = p.Category.Id,
            Quantity = p.Quantity,
            CustomerUnitPrice = p.Category.CustomerPrice,
            LaundryUnitPrice = p.Category.LaundryPrice,
        }));
        await db.SaveChangesAsync(cancellationToken);
        return (place, order);
    }

    /// <summary>A window whose laundry hour comes before its own pickup would make every order late: the return counts then.</summary>
    internal static void CopySlot(Order order, Infrastructure.Database.Entities.Slot slot)
    {
        order.SlotId = slot.Id;
        order.PickupFrom = slot.StartsAt;
        order.PickupTo = slot.EndsAt;
        order.LaundryDueAt = slot.LaundryDueAt > slot.EndsAt ? slot.LaundryDueAt : slot.ReturnDueAt;
        order.ReturnDueAt = slot.ReturnDueAt;
    }

    internal static void CopyAddress(Order order, AddressRow address)
    {
        order.ZoneId = address.ZoneId;
        order.AddressLabel = address.Label;
        order.AddressLine = address.Line;
        order.Location = address.Location;
    }

    private static string NewCode() => RandomNumberGenerator.GetInt32(10_000).ToString("D4", CultureInfo.InvariantCulture);
}
