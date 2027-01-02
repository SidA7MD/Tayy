namespace Thiyabi.Domain;

/// <summary>The accounts of docs/03-api.md, "The money ledger". A driver and a laundry each have their own.</summary>
public static class LedgerCode
{
    public const string Bankily = "bankily";
    public const string CashOffice = "cash:office";
    public const string CashShortage = "cash_shortage";
    public const string Claims = "claims";
    public const string LaundryCost = "laundry_cost";
    public const string Receivable = "receivable";
    public const string Revenue = "revenue";

    public static string CashOf(Guid driverId) => $"cash:driver:{driverId}";

    public static string PayableTo(Guid laundryId) => $"payable:laundry:{laundryId}";

    /// <summary>The kind the database keeps with the account.</summary>
    public static string KindOf(string code) => code switch
    {
        Revenue => "income",
        LaundryCost or Claims or CashShortage => "expense",
        _ when code.StartsWith("payable:", StringComparison.Ordinal) => "liability",
        _ => "asset",
    };

    /// <summary>The driver or the laundry of the account.</summary>
    public static Guid? OwnerOf(string code) =>
        code.StartsWith("cash:driver:", StringComparison.Ordinal) || code.StartsWith("payable:laundry:", StringComparison.Ordinal)
            ? Guid.Parse(code[(code.LastIndexOf(':') + 1)..])
            : null;
}

/// <summary>One line of an entry: plus is debit, minus is credit.</summary>
public sealed record Posting(string Account, int Amount);

/// <summary>What each event writes. The lines of an entry add up to zero; nothing to write is an empty list.</summary>
public static class LedgerPostings
{
    /// <summary>
    /// The laundry has earned its price when the order is ready. Corrected by hand, an order can be ready twice, or not any
    /// more, or with another laundry: the entry is then the difference with what is already written for it.
    /// </summary>
    public static IReadOnlyList<Posting> LaundryEarned(Guid? laundryId, int cost, IReadOnlyDictionary<string, int> written)
    {
        var wanted = new Dictionary<string, int>();
        if (laundryId is { } id && cost != 0)
        {
            wanted[LedgerCode.LaundryCost] = cost;
            wanted[LedgerCode.PayableTo(id)] = -cost;
        }

        return
        [
            .. wanted.Keys.Union(written.Keys).Order(StringComparer.Ordinal)
                .Select(account => new Posting(account, wanted.GetValueOrDefault(account) - written.GetValueOrDefault(account)))
                .Where(line => line.Amount != 0),
        ];
    }

    public static IReadOnlyList<Posting> Delivered(int total) => Move(LedgerCode.Receivable, LedgerCode.Revenue, total);

    /// <summary>Cash stays with the driver until it is handed over; without a driver it is at the office.</summary>
    public static IReadOnlyList<Posting> Paid(string method, int amount, Guid? driverId) => Move(
        method == "bankily" ? LedgerCode.Bankily : driverId is { } id ? LedgerCode.CashOf(id) : LedgerCode.CashOffice,
        LedgerCode.Receivable, amount);

    /// <summary>The driver owes nothing any more; what is missing is a loss, and what is too much makes the loss smaller.</summary>
    public static IReadOnlyList<Posting> HandedOver(Guid driverId, int expected, int counted) =>
    [
        .. new Posting[]
        {
            new(LedgerCode.CashOffice, counted), new(LedgerCode.CashShortage, expected - counted), new(LedgerCode.CashOf(driverId), -expected),
        }.Where(line => line.Amount != 0),
    ];

    public static IReadOnlyList<Posting> PaidOut(Guid laundryId, int amount) => Move(LedgerCode.PayableTo(laundryId), LedgerCode.Bankily, amount);

    /// <summary>The cash of the office that was put on the Bankily account, from which the laundries are paid.</summary>
    public static IReadOnlyList<Posting> Deposited(int amount) => Move(LedgerCode.Bankily, LedgerCode.CashOffice, amount);

    public static IReadOnlyList<Posting> Refunded(int amount) => Move(LedgerCode.Claims, LedgerCode.Bankily, amount);

    /// <summary>A delivered order whose price changed: the difference, up or down.</summary>
    public static IReadOnlyList<Posting> PriceChanged(int difference) => Move(LedgerCode.Receivable, LedgerCode.Revenue, difference);

    private static IReadOnlyList<Posting> Move(string debit, string credit, int amount) =>
        amount == 0 ? [] : [new(debit, amount), new(credit, -amount)];
}
