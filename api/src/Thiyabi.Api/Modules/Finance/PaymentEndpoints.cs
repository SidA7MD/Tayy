using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Domain;
using Order = Thiyabi.Api.Infrastructure.Database.Entities.Order;
using PaymentRow = Thiyabi.Api.Infrastructure.Database.Entities.Payment;

namespace Thiyabi.Api.Modules.Finance;

/// <summary>Contract: AdminPayment.</summary>
public sealed record AdminPayment(
    Guid Id, string OrderCode, string Customer, string Method, string Channel, int Amount, string? Reference, string Status, DateTime CreatedAt);

/// <summary>Contract: AdminPaymentPage.</summary>
public sealed record AdminPaymentPage(List<AdminPayment> Items, string? NextCursor);

/// <summary>Contract: PaymentCheck.</summary>
public sealed record PaymentCheck(bool? Found, string? Note);

/// <summary>Contract: RefundInput.</summary>
public sealed record RefundInput(int? Amount, string? Reference, string? Reason);

/// <summary>Contract: AdjustmentInput.</summary>
public sealed record AdjustmentInput(int? Amount, string? Reason);

/// <summary>The money of one order, by hand: a transfer found on the statement or not, a refund that was sent, a price that changes.</summary>
public static class PaymentEndpoints
{
    public static RouteGroupBuilder MapPayments(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/payments", ListPayments).WithName("listPayments").RequirePermission(Permissions.FinanceConfirm);
        adminApi.MapPost("/payments/{paymentId:guid}/check", CheckPayment).WithName("checkPayment")
            .RequirePermission(Permissions.FinanceConfirm).WithIdempotency();
        adminApi.MapPost("/payments/{paymentId:guid}/refund", RefundPayment).WithName("refundPayment")
            .RequirePermission(Permissions.FinanceConfirm).WithIdempotency();
        adminApi.MapPost("/orders/{orderId:guid}/adjustments", AdjustPrice).WithName("adjustPrice")
            .RequirePermission(Permissions.OrdersAdjustPrice).WithIdempotency();
        return adminApi;
    }

    /// <summary>The price may change after the count and before any payment.</summary>
    public static bool MayAdjust(Order order) =>
        order.ItemsTotal is not null && order.Status != OrderStatus.Cancelled && order.PaymentStatus == "unpaid";

    /// <summary>"pending" leaves out those the worker still asks Bankily about: there is nothing to do by hand yet.</summary>
    private static async Task<Results<Ok<AdminPaymentPage>, ProblemHttpResult>> ListPayments(
        string? status, string? cursor, int? limit, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        var before = Payouts.FromTheLast;
        if (status is not (null or "pending" or "confirmed" or "failed" or "refunded")) errors["status"] = ["one_of:pending,confirmed,failed,refunded"];
        if (limit is < 1 or > 100) errors["limit"] = ["between:1-100"];
        if (cursor is not null && !Guid.TryParse(cursor, out before)) errors["cursor"] = ["invalid"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        var size = limit ?? 20;
        var most = size + 1;
        var any = status is null;
        var wanted = status ?? "";
        var checkedUntil = time.GetUtcNow().UtcDateTime - BankilyPayments.CheckedFor;
        var rows = await db.Database.SqlQuery<AdminPayment>($"""
            select p.id as "Id", o.code as "OrderCode", o.contact_name as "Customer", p.method as "Method", p.channel as "Channel",
                   p.amount as "Amount", p.provider_reference as "Reference", p.status as "Status", p.created_at as "CreatedAt"
            from payments p
            join orders o on o.id = p.order_id
            where p.id < {before} and ({any} or p.status = {wanted})
              and not ({wanted} = 'pending' and p.channel = 'in_app' and p.created_at > {checkedUntil})
            order by p.id desc
            limit {most}
            """).ToListAsync(cancellationToken);
        return TypedResults.Ok(rows.Count > size ? new AdminPaymentPage(rows[..size], rows[size - 1].Id.ToString()) : new AdminPaymentPage(rows, null));
    }

    /// <summary>Found on the Bankily statement: it is money now. Not found: the order is unpaid again.</summary>
    private static async Task<Results<Ok<AdminPayment>, ProblemHttpResult>> CheckPayment(
        Guid paymentId, PaymentCheck body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var note = string.IsNullOrWhiteSpace(body.Note) ? null : body.Note.Trim();
        var errors = new Dictionary<string, string[]>();
        if (body.Found is null) errors["found"] = ["required"];
        if (note?.Length > 300) errors["note"] = ["length:0-300"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        var now = time.GetUtcNow();
        var actorId = Sessions.UserId(http.User);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        if (await LockAsync(db, paymentId, cancellationToken) is not var (order, payment))
        {
            return Missing("No such payment");
        }

        if (payment.Status != "pending" || (payment.Channel == "in_app" && payment.CreatedAt > now.UtcDateTime - BankilyPayments.CheckedFor))
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.InvalidTransition, "Not waiting for a check");
        }

        if (body.Found!.Value)
        {
            await BankilyPayments.ConfirmAsync(db, order, payment, null, actorId, now, cancellationToken);
        }
        else
        {
            payment.Status = "failed";
            order.PaymentStatus = "unpaid";
        }

        OrderMoves.AddNote(db, order, "payment_checked", new Actor(ActorKind.Admin, actorId), now, new { found = body.Found, note });
        Audit.Add(db, http, now, "payment.checked", "payment", paymentId, new { status = "pending" }, new { status = payment.Status, note });
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(ToContract(order, payment));
    }

    /// <summary>The money went back by hand; this records it. Never more than what was paid.</summary>
    private static async Task<Results<Ok<AdminPayment>, ProblemHttpResult>> RefundPayment(
        Guid paymentId, RefundInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var (reference, reason) = (body.Reference?.Trim(), body.Reason?.Trim());
        var errors = new Dictionary<string, string[]>();
        if (body.Amount is not > 0) errors["amount"] = ["at_least:1"];
        if (reference?.Length is not (>= 1 and <= 60)) errors["reference"] = ["length:1-60"];
        if (reason?.Length is not (>= 1 and <= 300)) errors["reason"] = ["length:1-300"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        var now = time.GetUtcNow();
        var actorId = Sessions.UserId(http.User);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        if (await LockAsync(db, paymentId, cancellationToken) is not var (order, payment))
        {
            return Missing("No such payment");
        }

        var refunded = (await db.Database.SqlQuery<int>($"""
            select coalesce(sum(l.amount), 0)::int as "Value"
            from ledger_entries e join ledger_lines l on l.entry_id = e.id join ledger_accounts a on a.id = l.account_id
            where e.order_id = {order.Id} and e.type = 'refund' and a.code = 'claims'
            """).ToListAsync(cancellationToken)).Single();
        var left = payment.Status == "confirmed" ? payment.Amount - refunded : 0;
        if (body.Amount > left)
        {
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.RefundTooHigh, $"At most {left} can go back");
        }

        var all = body.Amount == left;
        if (all)
        {
            payment.Status = "refunded";
        }

        order.PaymentStatus = all ? "refunded" : "part_refunded";
        await Ledger.PostRefundAsync(db, order, body.Amount!.Value, reference!, reason!, actorId, now, cancellationToken);
        OrderMoves.AddNote(db, order, "refunded", new Actor(ActorKind.Admin, actorId), now, new { amount = body.Amount, reason });
        Audit.Add(db, http, now, "payment.refunded", "payment", paymentId, null, new { amount = body.Amount, reference, reason });
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(ToContract(order, payment));
    }

    private static async Task<Results<Ok<AdminOrder>, ProblemHttpResult>> AdjustPrice(
        Guid orderId, AdjustmentInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var reason = body.Reason?.Trim();
        var errors = new Dictionary<string, string[]>();
        if (body.Amount is null or 0 or < -1_000_000 or > 1_000_000) errors["amount"] = ["not_zero"];
        if (reason?.Length is not (>= 1 and <= 300)) errors["reason"] = ["length:1-300"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        var now = time.GetUtcNow();
        var actorId = Sessions.UserId(http.User);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        if (await OrderMoves.LockAsync(db, orderId, cancellationToken) is not { } order)
        {
            return Missing("No such order");
        }

        if (!MayAdjust(order))
        {
            return order.PaymentStatus != "unpaid"
                ? Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.AlreadyPaid, "Record a refund instead")
                : Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.NotFinalPrice, "Not counted yet");
        }

        var amount = body.Amount!.Value;
        var before = checked(order.ItemsTotal!.Value + order.DeliveryFee - order.Discount + order.Adjustment);
        if (before + amount < 0)
        {
            return Invalid(new() { ["amount"] = [$"at_least:{-before}"] });
        }

        order.Adjustment += amount;
        if (order.Status == OrderStatus.Delivered)
        {
            await Ledger.PostPriceChangedAsync(db, order, amount, actorId, now, cancellationToken);
        }

        OrderMoves.AddNote(db, order, "price_adjusted", new Actor(ActorKind.Admin, actorId), now, new { amount, reason });
        Audit.Add(db, http, now, "order.price_adjusted", "order", orderId, new { total = before }, new { total = before + amount, reason });
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok((await AdminOrders.ReadAsync(db, orderId, http.User, now, cancellationToken))!);
    }

    /// <summary>The order first, as everywhere, then its payment as it is once the order is ours.</summary>
    private static async Task<(Order Order, PaymentRow Payment)?> LockAsync(ThiyabiDb db, Guid paymentId, CancellationToken cancellationToken)
    {
        var orderId = await db.Payments.Where(p => p.Id == paymentId).Select(p => (Guid?)p.OrderId).SingleOrDefaultAsync(cancellationToken);
        if (orderId is not { } id || await OrderMoves.LockAsync(db, id, cancellationToken) is not { } order)
        {
            return null;
        }

        return (order, await db.Payments.SingleAsync(p => p.Id == paymentId, cancellationToken));
    }

    private static AdminPayment ToContract(Order order, PaymentRow payment) => new(
        payment.Id, order.Code!, order.ContactName, payment.Method, payment.Channel, payment.Amount, payment.ProviderReference, payment.Status, payment.CreatedAt);

    private static ProblemHttpResult Missing(string title) => Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, title);

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
}
