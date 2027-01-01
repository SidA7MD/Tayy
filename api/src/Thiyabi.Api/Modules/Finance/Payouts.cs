using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Api.Modules.Rounds;
using PayoutRow = Thiyabi.Api.Infrastructure.Database.Entities.Payout;

namespace Thiyabi.Api.Modules.Finance;

/// <summary>Contract: Payout.</summary>
public sealed record Payout(
    Guid Id, string LaundryName, DateTime CutoffAt, int Orders, int Amount, string Status, string? Reference, DateTime? PaidAt, string? PayoutPhone);

/// <summary>Contract: PayoutPage.</summary>
public sealed record PayoutPage(List<Payout> Items, string? NextCursor);

/// <summary>Contract: PayoutRun.</summary>
public sealed record PayoutRun(DateTimeOffset? CutoffAt);

/// <summary>Contract: PayoutPaid.</summary>
public sealed record PayoutPaid(string? Reference);

/// <summary>Every Thursday, each laundry is paid for the orders that left it up to Wednesday midnight (docs/02-product.md).</summary>
public static class Payouts
{
    internal sealed record Owed(Guid LaundryId, Guid OrderId, int Amount);

    /// <summary>The ids follow the time, so the page before the first one starts here.</summary>
    internal static readonly Guid FromTheLast = Guid.AllBitsSet;

    public static RouteGroupBuilder MapPayouts(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/payouts", ListAdminPayouts).WithName("listAdminPayouts").RequirePermission(Permissions.FinanceConfirm);
        adminApi.MapPost("/payouts", PreparePayouts).WithName("preparePayouts").RequirePermission(Permissions.FinanceConfirm).WithIdempotency();
        adminApi.MapPost("/payouts/{payoutId:guid}/paid", MarkPayoutPaid).WithName("markPayoutPaid")
            .RequirePermission(Permissions.FinanceConfirm).WithIdempotency();
        return adminApi;
    }

    /// <summary>Today when it is Thursday and the laundry has not had this week's payout, else the next one.</summary>
    internal static DateOnly NextOn(DateOnly today, DateTime? lastCutoff)
    {
        var next = today.AddDays(((int)DayOfWeek.Thursday - (int)today.DayOfWeek + 7) % 7);
        return next == today && lastCutoff is { } cutoff && DateOnly.FromDateTime(cutoff) >= today ? next.AddDays(7) : next;
    }

    private static Task<Results<Ok<PayoutPage>, ProblemHttpResult>> ListAdminPayouts(
        string? cursor, int? limit, HttpRequest request, ThiyabiDb db, CancellationToken cancellationToken) =>
        PageAsync(db, null, cursor, limit, Rounds.Rounds.LanguageOf(request, "fr"), cancellationToken);

    /// <summary>
    /// Running it twice changes nothing: an order is in one payout only. An order that was late to say it had left joins the
    /// payout of its week while that one is not paid, else the next.
    /// </summary>
    private static async Task<Results<Created<List<Payout>>, ProblemHttpResult>> PreparePayouts(
        PayoutRun body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var now = time.GetUtcNow();
        if (body.CutoffAt is not { } asked || asked > now)
        {
            return Invalid(new() { ["cutoffAt"] = [body.CutoffAt is null ? "required" : "not_in_future"] });
        }

        var cutoff = asked.UtcDateTime;
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        await db.Database.ExecuteSqlInterpolatedAsync($"select pg_advisory_xact_lock(hashtext('payouts'))", cancellationToken);
        var owed = await db.Database.SqlQuery<Owed>($"""
            select a.owner_id as "LaundryId", o.id as "OrderId", sum(-l.amount)::int as "Amount"
            from ledger_accounts a
            join ledger_lines l on l.account_id = a.id
            join ledger_entries e on e.id = l.entry_id
            join orders o on o.id = e.order_id
            where a.code like 'payable:laundry:%' and a.owner_id is not null
              and (o.out_at <= {cutoff} or (o.status = 'cancelled' and o.cancelled_at <= {cutoff}))
              and not exists (select 1 from payout_orders p where p.order_id = o.id)
            group by a.owner_id, o.id
            having sum(-l.amount) > 0
            """).ToListAsync(cancellationToken);
        var prepared = await db.Payouts.Where(p => p.CutoffAt == cutoff).ToListAsync(cancellationToken);
        foreach (var laundry in owed.GroupBy(o => o.LaundryId))
        {
            var payout = prepared.SingleOrDefault(p => p.LaundryId == laundry.Key);
            if (payout?.Status == "paid")
            {
                continue;
            }

            if (payout is null)
            {
                payout = new PayoutRow { Id = Guid.CreateVersion7(now), LaundryId = laundry.Key, CutoffAt = cutoff, Status = "prepared" };
                db.Payouts.Add(payout);
                prepared.Add(payout);
            }

            var id = payout.Id;
            payout.Amount = checked(payout.Amount + laundry.Sum(o => o.Amount));
            db.PayoutOrders.AddRange(laundry.Select(o => new PayoutOrder { PayoutId = id, OrderId = o.OrderId, Amount = o.Amount }));
            Audit.Add(db, http, now, "payout.prepared", "payout", id, null, new { amount = payout.Amount, orders = laundry.Count() });
        }

        if (prepared.Count == 0)
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.NothingToPay, "No laundry has an order to be paid for");
        }

        await db.SaveChangesAsync(cancellationToken);
        var ids = prepared.Select(p => p.Id).ToHashSet();
        var all = await ReadAsync(db, null, FromTheLast, 500, Rounds.Rounds.LanguageOf(http.Request, "fr"), cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Created((string?)null, all.Where(p => ids.Contains(p.Id)).ToList());
    }

    private static async Task<Results<Ok<Payout>, ProblemHttpResult>> MarkPayoutPaid(
        Guid payoutId, PayoutPaid body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var reference = body.Reference?.Trim();
        if (reference?.Length is not (>= 1 and <= 60))
        {
            return Invalid(new() { ["reference"] = ["length:1-60"] });
        }

        var now = time.GetUtcNow();
        var actorId = Sessions.UserId(http.User);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        await db.Database.ExecuteSqlInterpolatedAsync($"select pg_advisory_xact_lock(hashtext('payouts'))", cancellationToken);
        if (await db.Payouts.SingleOrDefaultAsync(p => p.Id == payoutId, cancellationToken) is not { } payout)
        {
            return Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such payout");
        }

        if (payout.Status != "prepared")
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.InvalidTransition, "Paid before");
        }

        payout.Status = "paid";
        payout.Reference = reference;
        payout.PaidAt = now.UtcDateTime;
        payout.PaidBy = actorId;
        await Ledger.PostPayoutAsync(db, payout, actorId, now, cancellationToken);
        Audit.Add(db, http, now, "payout.paid", "payout", payoutId, null, new { amount = payout.Amount, reference });
        await db.SaveChangesAsync(cancellationToken);
        var paid = (await ReadAsync(db, payout.LaundryId, FromTheLast, 500, Rounds.Rounds.LanguageOf(http.Request, "fr"), cancellationToken)).Single(p => p.Id == payoutId);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(paid);
    }

    /// <summary>The last first, of one laundry or of all of them.</summary>
    internal static async Task<Results<Ok<PayoutPage>, ProblemHttpResult>> PageAsync(
        ThiyabiDb db, Guid? laundryId, string? cursor, int? limit, string language, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        var before = FromTheLast;
        if (limit is < 1 or > 100) errors["limit"] = ["between:1-100"];
        if (cursor is not null && !Guid.TryParse(cursor, out before)) errors["cursor"] = ["invalid"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        var size = limit ?? 20;
        var rows = await ReadAsync(db, laundryId, before, size + 1, language, cancellationToken);
        return TypedResults.Ok(rows.Count > size ? new PayoutPage(rows[..size], rows[size - 1].Id.ToString()) : new PayoutPage(rows, null));
    }

    internal static Task<List<Payout>> ReadAsync(
        ThiyabiDb db, Guid? laundryId, Guid before, int most, string language, CancellationToken cancellationToken)
    {
        var everyone = laundryId is null;
        var laundry = laundryId ?? Guid.Empty;
        return db.Database.SqlQuery<Payout>($"""
            select p.id as "Id", case when {language} = 'fr' then l.name_fr else l.name_ar end as "LaundryName", p.cutoff_at as "CutoffAt",
                   (select count(*) from payout_orders o where o.payout_id = p.id)::int as "Orders", p.amount as "Amount", p.status as "Status",
                   p.reference as "Reference", p.paid_at as "PaidAt", l.payout_phone as "PayoutPhone"
            from payouts p
            join laundries l on l.id = p.laundry_id
            where p.id < {before} and ({everyone} or p.laundry_id = {laundry})
            order by p.id desc
            limit {most}
            """).ToListAsync(cancellationToken);
    }

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
}
