namespace Thiyabi.Domain;

/// <summary>Pieces of one kind, with the two prices of one piece: what the customer pays and what the laundry receives.</summary>
public sealed record PricedPieces(int Quantity, int CustomerPrice, int LaundryPrice);

/// <summary>The delivery fee, and the amount of pieces from which it is free. Null: never free.</summary>
public sealed record DeliveryTerms(int Fee, int? FreeFrom);

/// <summary>Whole ouguiya. LaundryCost and Margin are for the admin; the customer never receives them.</summary>
public sealed record OrderPrice(int Pieces, int ItemsTotal, int LaundryCost, int DeliveryFee, int Discount, int Adjustment)
{
    public int Total => checked(ItemsTotal + DeliveryFee - Discount + Adjustment);

    public int Margin => checked(Total - LaundryCost);
}

/// <summary>
/// The only place that calculates a price (docs/02-product.md, "Price"). The estimate, the count and a correction
/// all come here, so they agree whenever the pieces do.
/// </summary>
public static class PriceCalculator
{
    public static int Amount(int quantity, int unitPrice)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(quantity);
        ArgumentOutOfRangeException.ThrowIfNegative(unitPrice);
        return checked(quantity * unitPrice);
    }

    public static OrderPrice Calculate(IReadOnlyCollection<PricedPieces> items, DeliveryTerms delivery, int discount = 0, int adjustment = 0)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(delivery.Fee);
        ArgumentOutOfRangeException.ThrowIfNegative(discount);

        var itemsTotal = items.Sum(item => Amount(item.Quantity, item.CustomerPrice));
        return new OrderPrice(
            Pieces: items.Sum(item => item.Quantity),
            ItemsTotal: itemsTotal,
            LaundryCost: items.Sum(item => Amount(item.Quantity, item.LaundryPrice)),
            DeliveryFee: itemsTotal >= delivery.FreeFrom ? 0 : delivery.Fee,
            Discount: discount,
            Adjustment: adjustment);
    }
}
