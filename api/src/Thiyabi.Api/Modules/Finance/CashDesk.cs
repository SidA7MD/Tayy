using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Api.Modules.Drivers;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Finance;

/// <summary>Contract: CashLine.</summary>
public sealed record CashLine(string OrderCode, string Customer, int Amount, DateTime At);

/// <summary>Contract: Handover. The difference is what was counted less what was expected.</summary>
public sealed record Handover(
    Guid Id, string DriverName, int Expected, int Declared, int? Counted, int? Difference, string Status, DateTime DeclaredAt);

/// <summary>Contract: CashStatement.</summary>
public sealed record CashStatement(int Balance, List<CashLine> Lines, int TasksDone, Handover? OpenHandover);

/// <summary>Contract: HandoverInput.</summary>
public sealed record HandoverInput(int? Declared);

/// <summary>Contract: HandoverConfirm.</summary>
public sealed record HandoverConfirm(int? Counted);

/// <summary>
/// The cash of a driver, from the door to the office. A handover closes the list: what he takes after it starts a new one,
/// even before the office has counted.
/// </summary>
public static class CashDesk
{
    private const int Shown = 30;

    public static RouteGroupBuilder MapDriverCash(this RouteGroupBuilder driverApi)
    {
        driverApi.MapGet("/cash", GetCash).WithName("getCash");
        driverApi.MapGet("/cash/handovers", ListMyHandovers).WithName("listMyHandovers");
        driverApi.MapPost("/cash/handovers", DeclareHandover).WithName("declareHandover").WithIdempotency();
        return driverApi;
    }

    public static RouteGroupBuilder MapHandovers(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/handovers", ListHandovers).WithName("listHandovers").RequirePermission(Permissions.FinanceConfirm);
        adminApi.MapPost("/handovers/{handoverId:guid}/confirm", ConfirmHandover).WithName("confirmHandover")
            .RequirePermission(Permissions.FinanceConfirm).WithIdempotency();
        return adminApi;
    }

    private static async Task<Ok<CashStatement>> GetCash(ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var driverId = Sessions.UserId(user);
        var today = RoundPlanner.Today(time.GetUtcNow());
        var account = LedgerCode.CashOf(driverId);
        var lines = await db.Database.SqlQuery<CashLine>($"""
            select o.code as "OrderCode", o.contact_name as "Customer", l.amount as "Amount", e.created_at as "At"
            from ledger_accounts a
            join ledger_lines l on l.account_id = a.id
            join ledger_entries e on e.id = l.entry_id
            join orders o on o.id = e.order_id
            where a.code = {account} and e.type = 'payment'
              and e.created_at > coalesce((select max(h.declared_at) from cash_handovers h where h.driver_id = {driverId}), '-infinity')
            order by e.created_at desc
            """).ToListAsync(cancellationToken);
        var open = (await ReadAsync(db, driverId, "declared", 1, cancellationToken)).SingleOrDefault();
        return TypedResults.Ok(new CashStatement(
            await DriverCash.ToHandOverAsync(db, driverId, cancellationToken), lines,
            await db.Stops.CountAsync(s => s.DriverId == driverId && s.Day == today && (s.Status == "done" || s.Status == "handed_over"), cancellationToken),
            open));
    }

    private static async Task<Ok<List<Handover>>> ListMyHandovers(ClaimsPrincipal user, ThiyabiDb db, CancellationToken cancellationToken) =>
        TypedResults.Ok(await ReadAsync(db, Sessions.UserId(user), null, Shown, cancellationToken));

    private static async Task<Results<Created<Handover>, ProblemHttpResult>> DeclareHandover(
        HandoverInput body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (body.Declared is not (>= 0 and <= 10_000_000))
        {
            return Invalid(new() { ["declared"] = ["between:0-10000000"] });
        }

        var driverId = Sessions.UserId(user);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);

        // One handover after the other, however often the button is pressed.
        await db.Database.ExecuteSqlInterpolatedAsync($"select 1 from drivers where user_id = {driverId} for update", cancellationToken);
        if (await db.CashHandovers.AnyAsync(h => h.DriverId == driverId && h.Status == "declared", cancellationToken))
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.HandoverOpen, "The office has not counted the last one");
        }

        if (await DriverCash.OfAsync(db, driverId, cancellationToken) <= 0)
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.NothingToHandOver, "No cash to hand over");
        }

        var now = time.GetUtcNow();
        db.CashHandovers.Add(new CashHandover
        {
            Id = Guid.CreateVersion7(now),
            DriverId = driverId,
            Declared = body.Declared.Value,
            Status = "declared",
            DeclaredAt = now.UtcDateTime,
        });
        await db.SaveChangesAsync(cancellationToken);
        var created = (await ReadAsync(db, driverId, "declared", 1, cancellationToken)).Single();
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Created((string?)null, created);
    }

    /// <summary>The ones to count first, then the latest.</summary>
    private static async Task<Results<Ok<List<Handover>>, ProblemHttpResult>> ListHandovers(
        string? status, ThiyabiDb db, CancellationToken cancellationToken) =>
        status is null or "declared" or "confirmed"
            ? TypedResults.Ok(await ReadAsync(db, null, status, 100, cancellationToken))
            : Invalid(new() { ["status"] = ["one_of:declared,confirmed"] });

    private static async Task<Results<Ok<Handover>, ProblemHttpResult>> ConfirmHandover(
        Guid handoverId, HandoverConfirm body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (body.Counted is not (>= 0 and <= 10_000_000))
        {
            return Invalid(new() { ["counted"] = ["between:0-10000000"] });
        }

        var now = time.GetUtcNow();
        var actorId = Sessions.UserId(http.User);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        await db.Database.ExecuteSqlInterpolatedAsync($"select 1 from cash_handovers where id = {handoverId} for update", cancellationToken);
        if (await db.CashHandovers.SingleOrDefaultAsync(h => h.Id == handoverId, cancellationToken) is not { } handover)
        {
            return Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such handover");
        }

        if (handover.Status != "declared")
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.InvalidTransition, "Counted before");
        }

        var expected = await DriverCash.OfAsync(db, handover.DriverId, cancellationToken)
            - await DriverCash.ToHandOverAsync(db, handover.DriverId, cancellationToken);
        handover.Counted = body.Counted;
        handover.Status = "confirmed";
        handover.ConfirmedAt = now.UtcDateTime;
        handover.ConfirmedBy = actorId;
        await Ledger.PostHandoverAsync(db, handover, expected, actorId, now, cancellationToken);
        Audit.Add(db, http, now, "handover.confirmed", "cash_handover", handoverId,
            new { expected, declared = handover.Declared }, new { counted = body.Counted });
        await db.SaveChangesAsync(cancellationToken);
        var confirmed = (await ReadAsync(db, handover.DriverId, "confirmed", Shown, cancellationToken)).Single(h => h.Id == handoverId);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(confirmed);
    }

    /// <summary>
    /// What was expected is never stored: for a handover that waits, the cash taken until it was declared; for a counted one,
    /// what its ledger entry took off the driver.
    /// </summary>
    private static async Task<List<Handover>> ReadAsync(
        ThiyabiDb db, Guid? driverId, string? status, int most, CancellationToken cancellationToken)
    {
        var everyone = driverId is null;
        var driver = driverId ?? Guid.Empty;
        var any = status is null;
        var wanted = status ?? "";
        return await db.Database.SqlQuery<Handover>($"""
            select h.id as "Id", u.full_name as "DriverName", x.expected as "Expected", h.declared as "Declared", h.counted as "Counted",
                   h.counted - x.expected as "Difference", h.status as "Status", h.declared_at as "DeclaredAt"
            from cash_handovers h
            join users u on u.id = h.driver_id
            cross join lateral (
              select coalesce(sum(case when h.status = 'confirmed' then -l.amount else l.amount end), 0)::int as expected
              from ledger_accounts a
              join ledger_lines l on l.account_id = a.id
              join ledger_entries e on e.id = l.entry_id
              where a.code = 'cash:driver:' || h.driver_id
                and case when h.status = 'confirmed' then e.type = 'cash_handover' and e.source_id = h.id
                         else e.type = 'cash_handover' or e.created_at <= h.declared_at end
            ) x
            where ({everyone} or h.driver_id = {driver}) and ({any} or h.status = {wanted})
            order by h.status = 'declared' desc, h.declared_at desc
            limit {most}
            """).ToListAsync(cancellationToken);
    }

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
}
