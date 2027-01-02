using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Domain;
using PaymentRow = Thiyabi.Api.Infrastructure.Database.Entities.Payment;
using PayoutRow = Thiyabi.Api.Infrastructure.Database.Entities.Payout;

namespace Thiyabi.Api.Modules.Finance;

/// <summary>
/// The only place that writes to the ledger. Each event is one entry, in the transaction of the change that caused it; the
/// database refuses an entry that does not add up to zero, and the same event twice.
/// </summary>
public static class Ledger
{
    internal sealed record Line(string Account, int Amount);

    /// <summary>
    /// Makes the ledger say what the laundry has earned for this locked order: its price once the order is ready, nothing
    /// before. Call it whenever that may have changed.
    /// </summary>
    public static async Task PostLaundryEarnedAsync(
        ThiyabiDb db, Order order, Guid? actorId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var written = await db.Database.SqlQuery<Line>($"""
            select a.code as "Account", sum(l.amount)::int as "Amount"
            from ledger_entries e join ledger_lines l on l.entry_id = e.id join ledger_accounts a on a.id = l.account_id
            where e.order_id = {order.Id} and (a.code = 'laundry_cost' or a.code like 'payable:laundry:%')
            group by a.code
            """).ToListAsync(cancellationToken);
        var earned = OrderStatus.IsAtLeast(order.Status, OrderStatus.Ready);
        var lines = LedgerPostings.LaundryEarned(
            earned ? order.LaundryId : null, earned ? order.LaundryCost ?? 0 : 0, written.ToDictionary(w => w.Account, w => w.Amount));
        var first = !await db.LedgerEntries.AnyAsync(e => e.Type == "laundry_earned" && e.SourceId == order.Id, cancellationToken);
        await PostAsync(db, first ? "laundry_earned" : "correction", first ? order.Id : Guid.CreateVersion7(now), order, lines, actorId, now, cancellationToken);
    }

    public static Task PostDeliveredAsync(ThiyabiDb db, Order order, int total, Guid? actorId, DateTimeOffset now, CancellationToken cancellationToken) =>
        PostAsync(db, "order_delivered", order.Id, order, LedgerPostings.Delivered(total), actorId, now, cancellationToken);

    /// <summary>Only a confirmed payment: a transfer typed at the door is money once it is found on the statement.</summary>
    public static Task PostPaymentAsync(
        ThiyabiDb db, Order order, PaymentRow payment, Guid? actorId, DateTimeOffset now, CancellationToken cancellationToken) =>
        payment.Status == "confirmed"
            ? PostAsync(db, "payment", payment.Id, order, LedgerPostings.Paid(payment.Method, payment.Amount, payment.CollectedBy), actorId, now, cancellationToken)
            : Task.CompletedTask;

    /// <summary>A delivered order is worth more or less than what was written at the door.</summary>
    public static Task PostPriceChangedAsync(
        ThiyabiDb db, Order order, int difference, Guid actorId, DateTimeOffset now, CancellationToken cancellationToken) =>
        PostAsync(db, "correction", Guid.CreateVersion7(now), order, LedgerPostings.PriceChanged(difference), actorId, now, cancellationToken);

    public static Task PostHandoverAsync(
        ThiyabiDb db, CashHandover handover, int expected, Guid actorId, DateTimeOffset now, CancellationToken cancellationToken) =>
        PostAsync(db, "cash_handover", handover.Id, null, "handover",
            LedgerPostings.HandedOver(handover.DriverId, expected, handover.Counted ?? 0), actorId, now, cancellationToken);

    public static Task PostPayoutAsync(ThiyabiDb db, PayoutRow payout, Guid actorId, DateTimeOffset now, CancellationToken cancellationToken) =>
        PostAsync(db, "payout", payout.Id, null, $"payout {payout.Reference}", LedgerPostings.PaidOut(payout.LaundryId, payout.Amount), actorId, now, cancellationToken);

    /// <summary>Money that only changes place: it is nobody's order, and each deposit is its own event.</summary>
    public static Task PostDepositAsync(ThiyabiDb db, int amount, string reference, Guid actorId, DateTimeOffset now, CancellationToken cancellationToken) =>
        PostAsync(db, "correction", Guid.CreateVersion7(now), null, $"deposit {reference}", LedgerPostings.Deposited(amount), actorId, now, cancellationToken);

    /// <summary>One payment can be given back in several times, so each refund is its own event.</summary>
    public static Task PostRefundAsync(
        ThiyabiDb db, Order order, int amount, string reference, string reason, Guid actorId, DateTimeOffset now, CancellationToken cancellationToken) =>
        PostAsync(db, "refund", Guid.CreateVersion7(now), order.Id, $"{order.Code} refund {reference}: {reason}", LedgerPostings.Refunded(amount), actorId, now, cancellationToken);

    private static Task PostAsync(
        ThiyabiDb db, string type, Guid sourceId, Order order, IReadOnlyList<Posting> lines, Guid? actorId, DateTimeOffset now,
        CancellationToken cancellationToken) =>
        PostAsync(db, type, sourceId, order.Id, $"{order.Code} {type}", lines, actorId, now, cancellationToken);

    private static async Task PostAsync(
        ThiyabiDb db, string type, Guid sourceId, Guid? orderId, string memo, IReadOnlyList<Posting> lines, Guid? actorId, DateTimeOffset now,
        CancellationToken cancellationToken)
    {
        if (lines.Count == 0)
        {
            return;
        }

        var codes = lines.Select(l => l.Account).ToList();
        foreach (var code in codes.Order(StringComparer.Ordinal))
        {
            // A new driver or laundry has no account until its first line.
            await db.Database.ExecuteSqlInterpolatedAsync($"""
                insert into ledger_accounts (id, code, kind, owner_id)
                values ({Guid.CreateVersion7(now)}, {code}, {LedgerCode.KindOf(code)}, {LedgerCode.OwnerOf(code)})
                on conflict (code) do nothing
                """, cancellationToken);
        }

        var accounts = await db.LedgerAccounts.AsNoTracking().Where(a => codes.Contains(a.Code)).ToDictionaryAsync(a => a.Code, a => a.Id, cancellationToken);
        db.LedgerEntries.Add(new LedgerEntry
        {
            Id = Guid.CreateVersion7(now),
            Type = type,
            SourceId = sourceId,
            OrderId = orderId,
            Memo = memo,
            CreatedBy = actorId,
            CreatedAt = now.UtcDateTime,
            LedgerLines = [.. lines.Select(l => new LedgerLine { AccountId = accounts[l.Account], Amount = l.Amount })],
        });
    }
}
