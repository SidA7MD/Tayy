using Thiyabi.Domain;

namespace Thiyabi.UnitTests;

public sealed class PriceCalculatorTests
{
    private static readonly DeliveryTerms Free = new(Fee: 0, FreeFrom: null);

    // TY-2481: 4 boubous, 5 melhfas and 10 other pieces.
    private static readonly PricedPieces[] Example = [new(4, 52, 50), new(5, 22, 20), new(10, 32, 30)];

    [Fact]
    public void The_example_order_gives_638_for_the_customer_600_for_the_laundry_and_38_margin()
    {
        var price = PriceCalculator.Calculate(Example, Free);

        Assert.Equal(19, price.Pieces);
        Assert.Equal(638, price.ItemsTotal);
        Assert.Equal(638, price.Total);
        Assert.Equal(600, price.LaundryCost);
        Assert.Equal(38, price.Margin);
    }

    [Theory]
    [InlineData(null!, 30)] // never free
    [InlineData(639, 30)]
    [InlineData(638, 0)]   // exactly the threshold is free
    public void Delivery_is_free_from_the_threshold(int? freeFrom, int fee)
    {
        var price = PriceCalculator.Calculate(Example, new DeliveryTerms(30, freeFrom));

        Assert.Equal(fee, price.DeliveryFee);
        Assert.Equal(638 + fee, price.Total);
    }

    [Fact]
    public void Discount_lowers_the_total_and_adjustment_moves_it_either_way()
    {
        Assert.Equal(618, PriceCalculator.Calculate(Example, Free, discount: 20).Total);
        Assert.Equal(588, PriceCalculator.Calculate(Example, Free, adjustment: -50).Total);
        Assert.Equal(658, PriceCalculator.Calculate(Example, Free, adjustment: 20).Total);
    }

    [Fact]
    public void Impossible_numbers_are_refused_instead_of_wrapping_around()
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => PriceCalculator.Amount(-1, 52));
        Assert.Throws<ArgumentOutOfRangeException>(() => PriceCalculator.Calculate(Example, Free, discount: -1));
        Assert.Throws<OverflowException>(() => PriceCalculator.Amount(int.MaxValue, 2));
    }
}
