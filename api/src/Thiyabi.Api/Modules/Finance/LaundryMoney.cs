using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Finance;

/// <summary>Contract: EarningsDay.</summary>
public sealed record EarningsDay(DateOnly Day, int Orders, int Pieces, int Amount);

/// <summary>Contract: Earnings.</summary>
public sealed record Earnings(int Total, DateOnly NextPayoutOn, List<EarningsDay> Days, Payout? LastPayout);

/// <summary>Contract: LaundryHistoryItem. Never add the customer's name, phone, address or price to it.</summary>
public sealed record LaundryHistoryItem(Guid OrderId, string Code, DateTime ReadyAt, int Pieces, int Amount, string Payment);

/// <summary>Contract: LaundryHistory.</summary>
public sealed record LaundryHistory(string? Month, int Orders, int Pieces, int Amount, List<LaundryHistoryItem> Items, string? NextCursor);

/// <summary>
/// "مستحقاتي": what Thiyabi owes a laundry and what it has paid. Read from the ledger, so an order that was corrected by hand
/// counts for what it is worth now, and the numbers are those of the finance page.
/// </summary>
public static class LaundryMoney
{
    internal sealed record Totals(int Orders, int Pieces, int Amount);

    internal sealed record Row(Guid OrderId, string Code, long Number, DateTime ReadyAt, int Pieces, int Amount, string Payment);

    public static RouteGroupBuilder MapLaundryMoney(this RouteGroupBuilder laundryApi)
    {
        laundryApi.MapGet("/earnings", GetEarnings).WithName("getEarnings");
        laundryApi.MapGet("/payouts", ListPayouts).WithName("listPayouts");
        laundryApi.MapGet("/payouts/{payoutId:guid}/orders", ListPayoutOrders).WithName("listPayoutOrders");
        laundryApi.MapGet("/history", ListHistory).WithName("listLaundryHistory");
        return laundryApi;
    }

    private static async Task<Ok<Earnings>> GetEarnings(
        ClaimsPrincipal user, HttpRequest request, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var laundryId = await LaundryOfAsync(db, user, cancellationToken);
        var account = LedgerCode.PayableTo(laundryId);
        var days = await db.Database.SqlQuery<EarningsDay>($"""
            select (w.ready_at at time zone 'UTC')::date as "Day", count(*)::int as "Orders", sum(w.pieces)::int as "Pieces", sum(w.amount)::int as "Amount"
            from (
              select coalesce(o.ready_at, o.cancelled_at, o.placed_at) as ready_at, sum(-l.amount) as amount,
                     coalesce((select sum(i.quantity) from order_items i where i.order_id = o.id and i.kind = 'counted'), 0) as pieces
              from ledger_accounts a
              join ledger_lines l on l.account_id = a.id
              join ledger_entries e on e.id = l.entry_id
              join orders o on o.id = e.order_id
              where a.code = {account} and not exists (select 1 from payout_orders p where p.order_id = o.id)
              group by o.id
              having sum(-l.amount) <> 0
            ) w
            group by 1
            order by 1 desc
            """).ToListAsync(cancellationToken);
        var last = (await Payouts.ReadAsync(db, laundryId, Payouts.FromTheLast, 1, Rounds.Rounds.LanguageOf(request), cancellationToken)).SingleOrDefault();
        return TypedResults.Ok(new Earnings(
            Math.Max(0, days.Sum(d => d.Amount)), Payouts.NextOn(RoundPlanner.Today(time.GetUtcNow()), last?.CutoffAt), days, last));
    }

    private static async Task<Results<Ok<PayoutPage>, ProblemHttpResult>> ListPayouts(
        string? cursor, int? limit, ClaimsPrincipal user, HttpRequest request, ThiyabiDb db, CancellationToken cancellationToken) =>
        await Payouts.PageAsync(db, await LaundryOfAsync(db, user, cancellationToken), cursor, limit, Rounds.Rounds.LanguageOf(request), cancellationToken);

    private static async Task<Results<Ok<List<LaundryHistoryItem>>, ProblemHttpResult>> ListPayoutOrders(
        Guid payoutId, ClaimsPrincipal user, ThiyabiDb db, CancellationToken cancellationToken)
    {
        var laundryId = await LaundryOfAsync(db, user, cancellationToken);
        if (!await db.Payouts.AnyAsync(p => p.Id == payoutId && p.LaundryId == laundryId, cancellationToken))
        {
            return Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such payout");
        }

        return TypedResults.Ok(await db.Database.SqlQuery<LaundryHistoryItem>($"""
            select o.id as "OrderId", o.code as "Code", coalesce(o.ready_at, o.cancelled_at, o.placed_at) as "ReadyAt",
                   coalesce((select sum(i.quantity) from order_items i where i.order_id = o.id and i.kind = 'counted'), 0)::int as "Pieces",
                   po.amount as "Amount", p.status as "Payment"
            from payout_orders po
            join payouts p on p.id = po.payout_id
            join orders o on o.id = po.order_id
            where po.payout_id = {payoutId}
            order by o.number desc
            """).ToListAsync(cancellationToken));
    }

    /// <summary>The jobs the laundry has earned something for, the last order first. The cursor is the number of the last one shown.</summary>
    private static async Task<Results<Ok<LaundryHistory>, ProblemHttpResult>> ListHistory(
        string? month, string? q, string? cursor, int? limit, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        var before = long.MaxValue;
        var digits = new string([.. (q ?? "").Where(char.IsAsciiDigit)]);
        var searching = !string.IsNullOrWhiteSpace(q);
        if (Month.Of(month, time.GetUtcNow()) is not { } period) return Invalid(new() { ["month"] = ["format:yyyy-MM"] });
        if (searching && digits.Length is 0 or > 12) errors["q"] = ["digits:1-12"];
        if (limit is < 1 or > 100) errors["limit"] = ["between:1-100"];
        if (cursor is not null && !long.TryParse(cursor, System.Globalization.CultureInfo.InvariantCulture, out before)) errors["cursor"] = ["invalid"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        var laundryId = await LaundryOfAsync(db, user, cancellationToken);
        var account = LedgerCode.PayableTo(laundryId);
        var like = $"%{digits}%";
        var size = limit ?? 20;
        var most = size + 1;
        var totals = (await db.Database.SqlQuery<Totals>($"""
            select count(*)::int as "Orders", coalesce(sum(w.pieces), 0)::int as "Pieces", coalesce(sum(w.amount), 0)::int as "Amount"
            from (
              select sum(-l.amount) as amount,
                     coalesce((select sum(i.quantity) from order_items i where i.order_id = o.id and i.kind = 'counted'), 0) as pieces
              from ledger_accounts a
              join ledger_lines l on l.account_id = a.id
              join ledger_entries e on e.id = l.entry_id
              join orders o on o.id = e.order_id
              where a.code = {account}
                and case when {searching} then o.number::text like {like}
                         else coalesce(o.ready_at, o.cancelled_at, o.placed_at) >= {period.From}
                              and coalesce(o.ready_at, o.cancelled_at, o.placed_at) < {period.Until} end
              group by o.id
              having sum(-l.amount) <> 0
            ) w
            """).ToListAsync(cancellationToken)).Single();
        var rows = await db.Database.SqlQuery<Row>($"""
            select o.id as "OrderId", o.code as "Code", o.number as "Number", coalesce(o.ready_at, o.cancelled_at, o.placed_at) as "ReadyAt",
                   coalesce((select sum(i.quantity) from order_items i where i.order_id = o.id and i.kind = 'counted'), 0)::int as "Pieces",
                   sum(-l.amount)::int as "Amount",
                   coalesce((select p.status from payout_orders po join payouts p on p.id = po.payout_id where po.order_id = o.id), 'waiting') as "Payment"
            from ledger_accounts a
            join ledger_lines l on l.account_id = a.id
            join ledger_entries e on e.id = l.entry_id
            join orders o on o.id = e.order_id
            where a.code = {account} and o.number < {before}
              and case when {searching} then o.number::text like {like}
                       else coalesce(o.ready_at, o.cancelled_at, o.placed_at) >= {period.From}
                            and coalesce(o.ready_at, o.cancelled_at, o.placed_at) < {period.Until} end
            group by o.id
            having sum(-l.amount) <> 0
            order by o.number desc
            limit {most}
            """).ToListAsync(cancellationToken);
        var items = rows.Take(size).Select(r => new LaundryHistoryItem(r.OrderId, r.Code, r.ReadyAt, r.Pieces, r.Amount, r.Payment)).ToList();
        return TypedResults.Ok(new LaundryHistory(
            searching ? null : period.Name, totals.Orders, totals.Pieces, totals.Amount, items,
            rows.Count > size ? rows[size - 1].Number.ToString(System.Globalization.CultureInfo.InvariantCulture) : null));
    }

    private static Task<Guid> LaundryOfAsync(ThiyabiDb db, ClaimsPrincipal user, CancellationToken cancellationToken)
    {
        var userId = Sessions.UserId(user);
        return db.LaundryUsers.Where(u => u.UserId == userId).Select(u => u.LaundryId).SingleAsync(cancellationToken);
    }

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
}
