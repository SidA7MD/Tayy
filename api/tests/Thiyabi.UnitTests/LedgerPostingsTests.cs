using Thiyabi.Domain;

namespace Thiyabi.UnitTests;

// TY-2481: 638 for the customer, 600 for the laundry, 38 margin.
public sealed class LedgerPostingsTests
{
    private static readonly Guid Driver = Guid.Parse("01970000-0000-7000-8000-000000000011");
    private static readonly Guid EnNour = Guid.Parse("01970000-0000-7000-8000-000000000401");
    private static readonly Guid AlBaraka = Guid.Parse("01970000-0000-7000-8000-000000000402");
    private static readonly Dictionary<string, int> Nothing = [];

    [Fact]
    public void The_example_order_paid_in_cash_leaves_its_margin()
    {
        IReadOnlyList<Posting>[] entries =
        [
            LedgerPostings.LaundryEarned(EnNour, 600, Nothing),
            LedgerPostings.Delivered(638),
            LedgerPostings.Paid("cash", 638, Driver),
        ];

        foreach (var entry in entries)
        {
            Assert.Equal(0, entry.Sum(line => line.Amount));
        }

        var balances = entries.SelectMany(e => e).GroupBy(l => l.Account).ToDictionary(g => g.Key, g => g.Sum(l => l.Amount));
        Assert.Equal(638, balances[LedgerCode.CashOf(Driver)]);
        Assert.Equal(0, balances[LedgerCode.Receivable]);
        Assert.Equal(-600, balances[LedgerCode.PayableTo(EnNour)]);
        Assert.Equal(38, -balances[LedgerCode.Revenue] - balances[LedgerCode.LaundryCost]);
    }

    [Fact]
    public void A_transfer_goes_to_Bankily_and_cash_without_a_driver_to_the_office()
    {
        Assert.Equal(new Posting(LedgerCode.Bankily, 638), LedgerPostings.Paid("bankily", 638, Driver)[0]);
        Assert.Equal(new Posting(LedgerCode.CashOffice, 638), LedgerPostings.Paid("cash", 638, null)[0]);
        Assert.Empty(LedgerPostings.Delivered(0));
    }

    [Fact]
    public void A_correction_writes_only_the_difference()
    {
        var written = new Dictionary<string, int> { [LedgerCode.LaundryCost] = 600, [LedgerCode.PayableTo(EnNour)] = -600 };

        Assert.Empty(LedgerPostings.LaundryEarned(EnNour, 600, written));
        Assert.Equal(-50, LedgerPostings.LaundryEarned(EnNour, 550, written).Single(l => l.Account == LedgerCode.LaundryCost).Amount);

        var moved = LedgerPostings.LaundryEarned(AlBaraka, 600, written);
        Assert.Equal(2, moved.Count); // the cost is the same, only the one we owe changes
        Assert.Equal(600, moved.Single(l => l.Account == LedgerCode.PayableTo(EnNour)).Amount);
        Assert.Equal(-600, moved.Single(l => l.Account == LedgerCode.PayableTo(AlBaraka)).Amount);

        Assert.Equal(0, LedgerPostings.LaundryEarned(null, 0, written).Sum(l => l.Amount));
    }

    [Fact]
    public void The_evening_and_the_Thursday_of_the_documentation()
    {
        Assert.Equal(
            [new(LedgerCode.CashOffice, 2330), new(LedgerCode.CashShortage, 10), new(LedgerCode.CashOf(Driver), -2340)],
            LedgerPostings.HandedOver(Driver, expected: 2340, counted: 2330));
        Assert.Equal(2, LedgerPostings.HandedOver(Driver, 2340, 2340).Count); // no gap, no line
        Assert.Equal(-5, LedgerPostings.HandedOver(Driver, 2340, 2345).Single(l => l.Account == LedgerCode.CashShortage).Amount);
        Assert.Equal([new(LedgerCode.PayableTo(EnNour), 22560), new(LedgerCode.Bankily, -22560)], LedgerPostings.PaidOut(EnNour, 22560));
        Assert.Equal([new(LedgerCode.Bankily, 2000), new(LedgerCode.CashOffice, -2000)], LedgerPostings.Deposited(2000));
        Assert.Equal([new(LedgerCode.Claims, 52), new(LedgerCode.Bankily, -52)], LedgerPostings.Refunded(52));
        Assert.Equal([new(LedgerCode.Receivable, -38), new(LedgerCode.Revenue, 38)], LedgerPostings.PriceChanged(-38));
    }

    [Theory]
    [InlineData("cash:office", "asset")]
    [InlineData("revenue", "income")]
    [InlineData("laundry_cost", "expense")]
    [InlineData("payable:laundry:01970000-0000-7000-8000-000000000401", "liability")]
    public void Each_account_has_its_kind(string code, string kind) => Assert.Equal(kind, LedgerCode.KindOf(code));

    [Fact]
    public void Only_drivers_and_laundries_own_an_account()
    {
        Assert.Equal(Driver, LedgerCode.OwnerOf(LedgerCode.CashOf(Driver)));
        Assert.Null(LedgerCode.OwnerOf(LedgerCode.CashOffice));
    }
}
