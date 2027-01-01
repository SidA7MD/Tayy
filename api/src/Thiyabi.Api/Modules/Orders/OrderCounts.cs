using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Modules.Catalog;
using Thiyabi.Api.Modules.Settings;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>Writes what was counted, and the final price with it (docs/03-api.md, "Counting").</summary>
public static class OrderCounts
{
    private const int MostPieces = 500; // of one kind, as order_items allows

    private sealed record UnitPrices(int Customer, int Laundry);

    /// <summary>
    /// Replaces the count of a locked order that has a laundry, at the prices of the list the order was placed with.
    /// Answers a field code and changes nothing when the pieces are wrong. The caller saves.
    /// </summary>
    public static async Task<string?> ApplyAsync(ThiyabiDb db, Order order, List<ItemInput>? items, CancellationToken cancellationToken)
    {
        var pieces = items?.Where(i => i?.Quantity is not 0).ToList() ?? [];
        if (pieces.Count == 0)
        {
            return "required";
        }

        var prices = await PricesOf(db, order, cancellationToken);
        if (pieces.Any(i => i?.CategoryId is null || i.Quantity is not (>= 1 and <= MostPieces))) return $"quantity:0-{MostPieces}";
        if (pieces.Any(i => !prices.ContainsKey(i.CategoryId!.Value))) return "unknown_category";
        if (pieces.DistinctBy(i => i.CategoryId).Count() != pieces.Count) return "duplicate_category";

        await ClearAsync(db, order, cancellationToken);
        var settings = await SettingValues.LoadAsync(db, cancellationToken);
        var counted = pieces.Select(i => (Id: i.CategoryId!.Value, Quantity: i.Quantity!.Value, Price: prices[i.CategoryId.Value])).ToList();

        // The fee was promised at booking: the count may make the delivery free, never add a fee.
        var price = PriceCalculator.Calculate(
            [.. counted.Select(c => new PricedPieces(c.Quantity, c.Price.Customer, c.Price.Laundry))],
            settings.Delivery with { Fee = order.DeliveryFee }, order.Discount, order.Adjustment);
        db.OrderItems.AddRange(counted.Select(c => new OrderItem
        {
            OrderId = order.Id,
            Kind = "counted",
            CategoryId = c.Id,
            Quantity = c.Quantity,
            CustomerUnitPrice = c.Price.Customer,
            LaundryUnitPrice = c.Price.Laundry,
        }));
        order.ItemsTotal = price.ItemsTotal;
        order.LaundryCost = price.LaundryCost;
        order.DeliveryFee = price.DeliveryFee;
        return null;
    }

    /// <summary>Forgets the count: the order shows its estimate again.</summary>
    public static async Task ClearAsync(ThiyabiDb db, Order order, CancellationToken cancellationToken)
    {
        await db.OrderItems.Where(i => i.OrderId == order.Id && i.Kind == "counted").ExecuteDeleteAsync(cancellationToken);
        order.ItemsTotal = null;
        order.LaundryCost = null;
    }

    /// <summary>A laundry whose contract has its own price for a garment is paid that one.</summary>
    private static async Task<Dictionary<Guid, UnitPrices>> PricesOf(ThiyabiDb db, Order order, CancellationToken cancellationToken)
    {
        var own = await db.LaundryPrices.AsNoTracking()
            .Where(p => p.PriceVersionId == order.PriceVersionId && p.LaundryId == order.LaundryId)
            .ToDictionaryAsync(p => p.CategoryId, p => p.LaundryPrice1, cancellationToken);
        var standard = await db.Prices.AsNoTracking().Where(p => p.PriceVersionId == order.PriceVersionId).ToListAsync(cancellationToken);
        return standard.ToDictionary(p => p.CategoryId, p => new UnitPrices(p.CustomerPrice, own.GetValueOrDefault(p.CategoryId, p.LaundryPrice)));
    }
}
