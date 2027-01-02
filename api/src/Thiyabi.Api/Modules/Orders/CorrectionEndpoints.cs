using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Api.Modules.Catalog;
using Thiyabi.Api.Modules.Finance;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Domain;
using PaymentRow = Thiyabi.Api.Infrastructure.Database.Entities.Payment;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>Contract: DeliverDone.</summary>
public sealed record DeliverDone(string? Method, int? Amount, string? Reference, DateTimeOffset? OccurredAt);

/// <summary>Contract: TransitionInput.</summary>
public sealed record TransitionInput(string? To, string? Reason, List<ItemInput>? Items, DeliverDone? Payment);

/// <summary>
/// forceTransition: a phone died, someone forgot a tap. The owner or the dispatcher puts the order where it really is,
/// with a reason, and everything around it follows: the count, the bags, the driver's stops, the payment.
/// </summary>
public static class CorrectionEndpoints
{
    public static RouteGroupBuilder MapCorrections(this RouteGroupBuilder adminApi)
    {
        adminApi.MapPost("/orders/{orderId:guid}/transition", ForceTransition).WithName("forceTransition")
            .RequirePermission(Permissions.OrdersCorrect).WithIdempotency();
        return adminApi;
    }

    /// <summary>
    /// Delivered and cancelled are final: the first has a payment, which only a refund undoes, and the second gave its place
    /// in the window away.
    /// </summary>
    public static bool Allowed(string from) => from is not (OrderStatus.Delivered or OrderStatus.Cancelled);

    private static async Task<Results<Ok<AdminOrder>, ProblemHttpResult>> ForceTransition(
        Guid orderId, TransitionInput body, HttpContext http, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var reason = body.Reason?.Trim();
        var errors = new Dictionary<string, string[]>();
        if (body.To is null || !OrderStatus.All.Contains(body.To)) errors["to"] = ["unknown"];
        if (reason?.Length is not (>= 1 and <= 300)) errors["reason"] = ["length:1-300"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        var now = time.GetUtcNow();
        var to = body.To!;
        var actor = new Actor(ActorKind.Admin, Sessions.UserId(user));
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var order = await OrderMoves.LockAsync(db, orderId, cancellationToken);
        if (order is null)
        {
            return Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such order");
        }

        // Its price is in a payout: the laundry has been told, or has the money.
        var inPayout = await db.PayoutOrders.AnyAsync(p => p.OrderId == orderId, cancellationToken);
        var from = order.Status;
        var needsLaundry = to is not (OrderStatus.Placed or OrderStatus.Cancelled);
        if (!Allowed(from) || from == to || (needsLaundry && order.LaundryId is null)
            || (inPayout && (body.Items is not null || !OrderStatus.IsAtLeast(to, OrderStatus.Ready))))
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.InvalidTransition, "Not from this state");
        }

        if (to == OrderStatus.Cancelled)
        {
            await OrderMoves.ForceCancelAsync(db, order, reason!, actor, now, cancellationToken);
        }
        else if (await PutAt(db, order, to, body, actor, now, cancellationToken) is { } wrong)
        {
            return Invalid(wrong);
        }
        else
        {
            OrderMoves.Force(db, order, to, actor, now, new { reason, corrected = true });
            order.OnHold = false; // someone of the team has looked at it and said where it is
            await Ledger.PostLaundryEarnedAsync(db, order, actor.UserId, now, cancellationToken);
        }

        Audit.Add(db, http, now, "order.corrected", "order", order.Id, new { status = from }, new { status = to, reason });
        await db.SaveChangesAsync(cancellationToken);
        await OrderIssues.CloseAsync(db, orderId, everything: false, now, cancellationToken);
        await LateAlerts.CatchUpAsync(db, orderId, now, cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok((await AdminOrders.ReadAsync(db, orderId, user, now, cancellationToken))!);
    }

    /// <summary>Everything around the order as it is in that state. The errors, with nothing saved, when something is missing.</summary>
    private static async Task<Dictionary<string, string[]>?> PutAt(
        ThiyabiDb db, Order order, string to, TransitionInput body, Actor actor, DateTimeOffset now, CancellationToken cancellationToken)
    {
        if (OrderStatus.IsAtLeast(to, OrderStatus.Washing))
        {
            if ((order.ItemsTotal is null || body.Items is not null)
                && await OrderCounts.ApplyAsync(db, order, body.Items, cancellationToken) is { } wrong)
            {
                return new() { ["items"] = [wrong] };
            }
        }
        else
        {
            await OrderCounts.ClearAsync(db, order, cancellationToken);
        }

        var driverId = await db.Stops.Where(s => s.OrderId == order.Id && s.Status != "failed" && s.Status != "cancelled")
            .OrderByDescending(s => s.Type == "delivery").ThenByDescending(s => s.Day).ThenByDescending(s => s.Position)
            .Select(s => (Guid?)s.DriverId).FirstOrDefaultAsync(cancellationToken);
        if (to == OrderStatus.Delivered && await Pay(db, order, body.Payment, driverId, actor, now, cancellationToken) is { } unpaid)
        {
            return unpaid;
        }

        await MoveBags(db, order, to, driverId, now, cancellationToken);
        if (to is OrderStatus.Ready or OrderStatus.OutForDelivery)
        {
            await db.SaveChangesAsync(cancellationToken); // the planner reads where the bags are
            await RoundPlanner.PlanWayBackAsync(db, order, now, cancellationToken);
            await db.SaveChangesAsync(cancellationToken); // and the lines below read its stops
        }

        await MoveStops(db, order, to, now, cancellationToken);
        if (to == OrderStatus.Placed)
        {
            order.LaundryId = null;
        }

        return null;
    }

    /// <summary>What is still due, paid at the door. Nothing is recorded when it was paid before.</summary>
    private static async Task<Dictionary<string, string[]>?> Pay(
        ThiyabiDb db, Order order, DeliverDone? payment, Guid? driverId, Actor actor, DateTimeOffset now, CancellationToken cancellationToken)
    {
        if (payment is null)
        {
            return new() { ["payment"] = ["required"] };
        }

        var total = checked(order.ItemsTotal!.Value + order.DeliveryFee - order.Discount + order.Adjustment);
        var due = total - await db.Payments.Where(p => p.OrderId == order.Id && p.Status == "confirmed").SumAsync(p => p.Amount, cancellationToken);
        var errors = new Dictionary<string, string[]>();
        if (await db.Payments.AnyAsync(p => p.OrderId == order.Id && p.Status == "pending", cancellationToken)) errors["payment"] = ["pending"];
        if (payment.Method is not ("cash" or "bankily" or "already_paid")) errors["payment.method"] = ["one_of:cash,bankily,already_paid"];
        else if ((payment.Method == "already_paid") != (due <= 0)) errors["payment.method"] = [due <= 0 ? "already_paid" : "not_paid"];
        if (payment.Amount != Math.Max(due, 0)) errors["payment.amount"] = [$"must_equal:{Math.Max(due, 0)}"];
        if (payment.OccurredAt is null || payment.OccurredAt > now.AddMinutes(5)) errors["payment.occurredAt"] = ["not_in_future"];
        var reference = string.IsNullOrWhiteSpace(payment.Reference) ? null : payment.Reference.Trim();
        if (reference?.Length > 60) errors["payment.reference"] = ["length:0-60"];
        else if (payment.Method == "bankily" && reference is null) errors["payment.reference"] = ["required"];
        else if (reference is not null && await db.Payments.AnyAsync(p => p.Method == payment.Method && p.ProviderReference == reference, cancellationToken))
            errors["payment.reference"] = ["used"];
        if (errors.Count > 0)
        {
            return errors;
        }

        await Ledger.PostDeliveredAsync(db, order, total, actor.UserId, now, cancellationToken);
        order.PaymentStatus = "paid";
        if (due <= 0)
        {
            return null;
        }

        order.PaymentMethod = payment.Method!;
        var paid = new PaymentRow
        {
            Id = Guid.CreateVersion7(now),
            OrderId = order.Id,
            Method = payment.Method!,
            Channel = "door",
            Amount = due,
            Status = "confirmed",
            CollectedBy = driverId,
            ProviderReference = reference,
            CreatedAt = payment.OccurredAt!.Value.UtcDateTime,
            ConfirmedAt = now.UtcDateTime,
            ConfirmedBy = actor.UserId,
        };
        db.Payments.Add(paid);
        await Ledger.PostPaymentAsync(db, order, paid, actor.UserId, now, cancellationToken);
        return null;
    }

    /// <summary>Nobody sealed them in an app: the letters follow the bags the customer booked.</summary>
    private static async Task MoveBags(ThiyabiDb db, Order order, string to, Guid? driverId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        if (!OrderStatus.IsAtLeast(to, OrderStatus.PickedUp))
        {
            await db.OrderBags.Where(b => b.OrderId == order.Id).ExecuteDeleteAsync(cancellationToken);
            return;
        }

        var holder = to switch
        {
            OrderStatus.AtLaundry or OrderStatus.Washing or OrderStatus.Ready => "laundry",
            OrderStatus.Delivered => "customer",
            _ => "driver",
        };
        if (await db.OrderBags.Where(b => b.OrderId == order.Id)
            .ExecuteUpdateAsync(set => set.SetProperty(b => b.HeldBy, holder), cancellationToken) > 0)
        {
            return;
        }

        db.OrderBags.AddRange(Enumerable.Range(0, order.DeclaredBags).Select(i => new OrderBag
        {
            OrderId = order.Id,
            Letter = (char)('A' + i),
            HeldBy = holder,
            SealedAt = now.UtcDateTime,
            SealedBy = driverId,
        }));
    }

    /// <summary>A stop is done when the order is past it, and waits again when it is not.</summary>
    private static async Task MoveStops(ThiyabiDb db, Order order, string to, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var stops = await db.Stops.Where(s => s.OrderId == order.Id && s.Status != "failed" && s.Status != "cancelled").ToListAsync(cancellationToken);
        foreach (var stop in stops)
        {
            var doneFrom = stop.Type switch
            {
                StopType.Pickup => OrderStatus.PickedUp,
                StopType.Dropoff => OrderStatus.AtLaundry,
                StopType.Collect => OrderStatus.OutForDelivery,
                _ => OrderStatus.Delivered,
            };
            if (to == OrderStatus.Placed
                || (stop.Type is StopType.Collect or StopType.Delivery && !OrderStatus.IsAtLeast(to, OrderStatus.Ready)))
            {
                stop.Status = "cancelled"; // the way back is planned when the laundry is ready
            }
            else if (!OrderStatus.IsAtLeast(to, doneFrom))
            {
                var setOff = (stop.Type == "pickup" && to == OrderStatus.PickupEnRoute) || (stop.Type == "delivery" && to == OrderStatus.OutForDelivery);
                stop.Status = setOff ? "en_route" : "pending";
                stop.StartedAt = setOff ? stop.StartedAt ?? now.UtcDateTime : null;
                stop.ArrivedAt = null;
                stop.FinishedAt = null;
            }
            else if (stop.Status != "done")
            {
                stop.Status = "done";
                stop.FinishedAt = now.UtcDateTime;
            }
        }
    }

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
}
