using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Api.Modules.Customers;
using Thiyabi.Api.Modules.Files;
using Thiyabi.Api.Modules.Finance;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Domain;
using Issue = Thiyabi.Api.Modules.Orders.Issue;
using PaymentRow = Thiyabi.Api.Infrastructure.Database.Entities.Payment;

namespace Thiyabi.Api.Modules.Rounds;

/// <summary>Contract: Occurred. The place is kept from phase 6 on, when customers follow the driver.</summary>
public sealed record Occurred(DateTimeOffset? OccurredAt, MapPointInput? Location);

/// <summary>Contract: PickupDone.</summary>
public sealed record PickupDone(List<string>? BagLetters, string? Code, string? CodeMissingReason, DateTimeOffset? OccurredAt);

/// <summary>Contract: DropoffDone.</summary>
public sealed record DropoffDone(List<string>? BagLetters, DateTimeOffset? OccurredAt);

/// <summary>Contract: CollectDone.</summary>
public sealed record CollectDone(List<string>? BagLetters, string? Code, DateTimeOffset? OccurredAt);

/// <summary>Contract: StopFailed.</summary>
public sealed record StopFailed(string? Reason, string? Note, List<Guid>? FileIds, DateTimeOffset? OccurredAt);

/// <summary>Contract: IssueInput.</summary>
public sealed record IssueInput(string? Type, string? Description, int? Pieces, List<Guid>? FileIds);

/// <summary>
/// The seven actions of a driver at a stop, and driverIssue. They may arrive hours later, from a phone that had no network:
/// each says when it happened, and one that was already done answers with the stop as it is.
/// </summary>
public static class StopEndpoints
{
    /// <summary>A wrong code sent later than this was typed without network: the bags have left, so it is accepted and flagged.</summary>
    private static readonly TimeSpan Live = TimeSpan.FromMinutes(2);

    private static readonly string[] Finished = ["done", "handed_over"];

    /// <summary>One action on a locked order: what it needs to know, and when it happened.</summary>
    private sealed record Moment(ThiyabiDb Db, Order Order, Stop Stop, Actor Driver, DateTimeOffset At, DateTimeOffset Now, bool Late)
    {
        public bool Move(string to, object? data = null) => OrderMoves.TryMove(Db, Order, to, Driver, At, data);
    }

    public static RouteGroupBuilder MapStops(this RouteGroupBuilder driverApi)
    {
        var stops = driverApi.MapGroup("/stops/{stopId:guid}");
        stops.MapPost("/start", Start).WithName("startStop").WithIdempotency();
        stops.MapPost("/arrive", Arrive).WithName("arriveStop").WithIdempotency();
        stops.MapPost("/pickup", Pickup).WithName("completePickup").WithIdempotency();
        stops.MapPost("/dropoff", Dropoff).WithName("completeDropoff").WithIdempotency();
        stops.MapPost("/collect", Collect).WithName("completeCollect").WithIdempotency();
        stops.MapPost("/deliver", Deliver).WithName("completeDelivery").WithIdempotency();
        stops.MapPost("/fail", Fail).WithName("failStop").WithIdempotency();
        driverApi.MapPost("/orders/{orderId:guid}/issues", ReportIssue).WithName("driverIssue").WithIdempotency();
        return driverApi;
    }

    private static Task<Results<Ok<StopResult>, ProblemHttpResult>> Start(
        Guid stopId, Occurred body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken) =>
        ActAsync(http, db, time, stopId, type: null, body.OccurredAt, async moment =>
        {
            var (order, stop) = (moment.Order, moment.Stop);
            if (stop.Status is "en_route" or "arrived")
            {
                await BringToTodayAsync(moment, cancellationToken);
                return null;
            }

            if (!await db.Drivers.AnyAsync(d => d.UserId == stop.DriverId && d.OnDuty, cancellationToken))
            {
                return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.OffDuty, "Go on duty first");
            }

            var ready = stop.Status == "pending" && stop.Type switch
            {
                StopType.Pickup => order.Status == OrderStatus.PickupEnRoute || moment.Move(OrderStatus.PickupEnRoute),
                StopType.Dropoff => order.Status == OrderStatus.PickedUp,
                StopType.Collect => order.Status == OrderStatus.Ready && !order.OnHold,
                _ => order.Status == OrderStatus.OutForDelivery || await TakeFromOfficeAsync(moment, cancellationToken),
            };
            if (!ready)
            {
                return NotNow();
            }

            stop.Status = "en_route";
            stop.StartedAt = moment.At.UtcDateTime;
            await BringToTodayAsync(moment, cancellationToken);
            await WithTheVisitAsync(moment, cancellationToken);
            return null;
        }, cancellationToken);

    private static Task<Results<Ok<StopResult>, ProblemHttpResult>> Arrive(
        Guid stopId, Occurred body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken) =>
        ActAsync(http, db, time, stopId, type: null, body.OccurredAt, async moment =>
        {
            if (moment.Stop.Status == "arrived")
            {
                return null;
            }

            if (moment.Stop.Status != "en_route")
            {
                return NotNow();
            }

            moment.Stop.Status = "arrived";
            moment.Stop.ArrivedAt = moment.At.UtcDateTime;
            await WithTheVisitAsync(moment, cancellationToken);
            return null;
        }, cancellationToken);

    /// <summary>The bags leave their owner: sealed A, B, C… and proved by the customer's code, or a reason why there is none.</summary>
    private static async Task<Results<Ok<StopResult>, ProblemHttpResult>> Pickup(
        Guid stopId, PickupDone body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        if (Letters(body.BagLetters) is not { } letters) return Invalid(new() { ["bagLetters"] = ["letters:A-T"] });
        if (body.Code is not null && !IsCode(body.Code)) errors["code"] = ["digits:4"];
        if (body.CodeMissingReason is not (null or "no_phone" or "refused" or "other")) errors["codeMissingReason"] = ["one_of:no_phone,refused,other"];
        else if ((body.Code is null) == (body.CodeMissingReason is null)) errors["code"] = ["code_or_reason"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        return await ActAsync(http, db, time, stopId, StopType.Pickup, body.OccurredAt, moment =>
        {
            var order = moment.Order;
            if (moment.Stop.Status is not ("en_route" or "arrived"))
            {
                return Answer(NotNow());
            }

            // Two bags are A and B. How many there really are wins over the booking.
            if (!letters.SequenceEqual(Enumerable.Range(0, letters.Count).Select(i => (char)('A' + i))))
            {
                return Answer(WrongBags());
            }

            var wrong = body.Code is not null && body.Code != order.PickupCode;
            if (wrong && !moment.Late)
            {
                return Answer(WrongCode());
            }

            if (!moment.Move(OrderStatus.PickedUp, new { bags = letters.Count, code = wrong ? "wrong" : body.Code is null ? body.CodeMissingReason : "right" }))
            {
                return Answer(NotNow());
            }

            db.OrderBags.AddRange(letters.Select(letter => new OrderBag
            {
                OrderId = order.Id,
                Letter = letter,
                HeldBy = "driver",
                SealedAt = moment.At.UtcDateTime,
                SealedBy = moment.Stop.DriverId,
            }));
            if (wrong)
            {
                DriverIssues.Add(db, order, moment.Stop.DriverId, "code_mismatch", "wrong_code_offline", null, blocks: true, [], moment.Now);
            }
            else if (body.Code is null)
            {
                DriverIssues.Add(db, order, moment.Stop.DriverId, "code_mismatch", $"no_code:{body.CodeMissingReason}", null, blocks: false, [], moment.Now);
            }

            Finish(moment, "done");
            return Answer(null);
        }, cancellationToken);
    }

    /// <summary>The driver leaves at once; the bags are still his until the laundry says it has them.</summary>
    private static async Task<Results<Ok<StopResult>, ProblemHttpResult>> Dropoff(
        Guid stopId, DropoffDone body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (Letters(body.BagLetters) is not { } letters)
        {
            return Invalid(new() { ["bagLetters"] = ["letters:A-T"] });
        }

        // An order on hold waits, but not in the driver's box: the laundry keeps the bags.
        return await ActAsync(http, db, time, stopId, StopType.Dropoff, body.OccurredAt, async moment =>
        {
            if (moment.Order.Status != OrderStatus.PickedUp)
            {
                return NotNow();
            }

            if (!await HoldsAsync(db, moment.Order.Id, "driver", letters, cancellationToken))
            {
                return WrongBags();
            }

            OrderMoves.AddNote(db, moment.Order, "handed_to_laundry", moment.Driver, moment.At, new { bags = letters.Count });
            Finish(moment, "handed_over");
            return null;
        }, cancellationToken);
    }

    /// <summary>The clean bags of one order, proved by the code the laundry reads out.</summary>
    private static async Task<Results<Ok<StopResult>, ProblemHttpResult>> Collect(
        Guid stopId, CollectDone body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        var letters = Letters(body.BagLetters);
        if (letters is null) errors["bagLetters"] = ["letters:A-T"];
        if (!IsCode(body.Code)) errors["code"] = ["digits:4"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        return await ActAsync(http, db, time, stopId, StopType.Collect, body.OccurredAt, async moment =>
        {
            var order = moment.Order;
            if (order.Status != OrderStatus.Ready)
            {
                return NotNow();
            }

            if (!await HoldsAsync(db, order.Id, "laundry", letters!, cancellationToken))
            {
                return WrongBags();
            }

            var wrong = body.Code != order.LaundryCode && !await IsCodeOfVisitAsync(moment, body.Code!, cancellationToken);
            if (wrong && !moment.Late)
            {
                return WrongCode();
            }

            if (!moment.Move(OrderStatus.OutForDelivery, new { bags = letters!.Count, code = wrong ? "wrong" : "right" }))
            {
                return NotNow();
            }

            if (wrong)
            {
                // Flagged, not held: the clothes may already be back with their owner.
                DriverIssues.Add(db, order, moment.Stop.DriverId, "code_mismatch", "wrong_laundry_code_offline", null, blocks: false, [], moment.Now);
            }

            await GiveBagsAsync(db, order.Id, "driver", cancellationToken);
            Finish(moment, "done");
            await BringToTodayAsync(moment, cancellationToken);
            return null;
        }, cancellationToken);
    }

    /// <summary>In one transaction: the stop, the order, the payment and the ledger.</summary>
    private static async Task<Results<Ok<StopResult>, ProblemHttpResult>> Deliver(
        Guid stopId, DeliverDone body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var reference = string.IsNullOrWhiteSpace(body.Reference) ? null : body.Reference.Trim();
        var errors = new Dictionary<string, string[]>();
        if (body.Method is not ("cash" or "bankily" or "already_paid")) errors["method"] = ["one_of:cash,bankily,already_paid"];
        if (body.Amount is not >= 0) errors["amount"] = ["at_least:0"];
        if (reference?.Length > 60) errors["reference"] = ["length:1-60"];
        else if (body.Method == "bankily" && reference is null) errors["reference"] = ["required"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        try
        {
            return await ActAsync(http, db, time, stopId, StopType.Delivery, body.OccurredAt, async moment =>
            {
                var (order, stop, driver) = (moment.Order, moment.Stop, moment.Driver);
                if (stop.Status is not ("en_route" or "arrived") || order.ItemsTotal is null)
                {
                    return NotNow();
                }

                await db.Payments.Where(p => p.OrderId == order.Id).LoadAsync(cancellationToken); // DueOf reads them
                var due = Rounds.DueOf(order)!.Value;
                if (body.Amount != due || (body.Method == "already_paid") != (due == 0))
                {
                    return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.AmountMismatch, "Not the amount due");
                }

                var transfer = body.Method == "bankily";
                if (transfer && await db.Payments.AnyAsync(p => p.Method == "bankily" && p.ProviderReference == reference, cancellationToken))
                {
                    return ReferenceUsed();
                }

                if (!moment.Move(OrderStatus.Delivered, new { method = body.Method, amount = due }))
                {
                    return NotNow();
                }

                var total = checked(order.ItemsTotal.Value + order.DeliveryFee - order.Discount + order.Adjustment);
                await Ledger.PostDeliveredAsync(db, order, total, driver.UserId, moment.Now, cancellationToken);
                if (due > 0)
                {
                    var payment = new PaymentRow
                    {
                        Id = Guid.CreateVersion7(moment.Now),
                        OrderId = order.Id,
                        Method = body.Method!,
                        Channel = "door",
                        Amount = due,
                        Status = transfer ? "pending" : "confirmed", // a transfer waits for your Bankily statement
                        CollectedBy = stop.DriverId,
                        ProviderReference = transfer ? reference : null,
                        CreatedAt = moment.At.UtcDateTime,
                        ConfirmedAt = transfer ? null : moment.Now.UtcDateTime,
                        ConfirmedBy = transfer ? null : driver.UserId,
                    };
                    db.Payments.Add(payment);
                    await Ledger.PostPaymentAsync(db, order, payment, driver.UserId, moment.Now, cancellationToken);
                    order.PaymentMethod = body.Method!;
                }

                if (order.PaymentStatus == "unpaid")
                {
                    order.PaymentStatus = transfer ? "pending" : "paid";
                }

                await GiveBagsAsync(db, order.Id, "customer", cancellationToken);
                Finish(moment, "done");
                return null;
            }, cancellationToken);
        }
        catch (DbUpdateException e) when (e.InnerException is PostgresException
        {
            SqlState: PostgresErrorCodes.UniqueViolation,
            ConstraintName: "ux_payments_reference",
        })
        {
            return ReferenceUsed(); // two phones typed the same transfer at the same moment
        }
    }

    /// <summary>The stop closes, what depended on it too, and dispatch decides what comes next.</summary>
    private static async Task<Results<Ok<StopResult>, ProblemHttpResult>> Fail(
        Guid stopId, StopFailed body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var note = string.IsNullOrWhiteSpace(body.Note) ? null : body.Note.Trim();
        var errors = new Dictionary<string, string[]>();
        if (body.Reason is not ("no_answer" or "absent" or "refused" or "wrong_address" or "laundry_closed" or "bag_mismatch" or "vehicle" or "other"))
            errors["reason"] = ["unknown"];
        if (note?.Length > 500) errors["note"] = ["length:0-500"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        return await ActAsync(http, db, time, stopId, type: null, body.OccurredAt, async moment =>
        {
            var (order, stop) = (moment.Order, moment.Stop);
            if (stop.Status == "failed")
            {
                return null;
            }

            var photos = await FileEndpoints.TakeAsync(db, body.FileIds, stop.DriverId, moment.Now, cancellationToken);
            if (photos is null)
            {
                return Invalid(new() { ["fileIds"] = ["unknown"] });
            }

            var started = stop.Status is "en_route" or "arrived";
            var closed = stop.Type switch
            {
                StopType.Pickup => started && moment.Move(OrderStatus.Dispatched, new { reason = body.Reason }),
                StopType.Delivery => started && moment.Move(OrderStatus.Ready, new { reason = body.Reason }),
                StopType.Dropoff => order.Status == OrderStatus.PickedUp,
                _ => order.Status == OrderStatus.Ready,
            };
            if (!closed)
            {
                return NotNow();
            }

            if (stop.Type == StopType.Delivery)
            {
                await GiveBagsAsync(db, order.Id, "office", cancellationToken); // they wait there for the next try
            }

            // Without the bags there is nothing to leave at the laundry, nor to bring back.
            var then = stop.Type switch { StopType.Pickup => StopType.Dropoff, StopType.Collect => StopType.Delivery, _ => null };
            if (then is not null)
            {
                await db.Stops.Where(s => s.OrderId == order.Id && s.Type == then && s.Status == "pending")
                    .ExecuteUpdateAsync(set => set.SetProperty(s => s.Status, "cancelled"), cancellationToken);
            }

            Finish(moment, "failed");
            stop.FailReason = body.Reason;
            stop.Note = note;
            DriverIssues.Add(db, order, stop.DriverId,
                body.Reason switch { "no_answer" or "absent" => "customer_absent", "bag_mismatch" => "wrong_bag", _ => "other" },
                note is null ? body.Reason! : $"{body.Reason}: {note}", null, blocks: body.Reason == "bag_mismatch", photos, moment.Now);
            return null;
        }, cancellationToken);
    }

    /// <summary>A problem that does not stop the round. Wrong bags put the order on hold.</summary>
    private static async Task<Results<Created<Issue>, ProblemHttpResult>> ReportIssue(
        Guid orderId, IssueInput body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (OrderIssues.Check(body) is { } refusal)
        {
            return refusal;
        }

        var now = time.GetUtcNow();
        var driverId = Sessions.UserId(user);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var order = await db.Stops.AnyAsync(s => s.OrderId == orderId && s.DriverId == driverId && s.Status != "cancelled", cancellationToken)
            ? await OrderMoves.LockAsync(db, orderId, cancellationToken)
            : null;
        if (order is null)
        {
            return Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such order");
        }

        if (await FileEndpoints.TakeAsync(db, body.FileIds, driverId, now, cancellationToken) is not { } photos)
        {
            return Invalid(new() { ["fileIds"] = ["unknown"] });
        }

        var open = order.Status is not (OrderStatus.Delivered or OrderStatus.Cancelled);
        var issue = DriverIssues.Add(db, order, driverId, body.Type!, body.Description!.Trim(), body.Pieces, blocks: open && body.Type == "wrong_bag", photos, now);
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Created((string?)null, OrderIssues.ToContract(issue, order));
    }

    /// <summary>
    /// The same frame for every action: the stop is this driver's, the order is locked before the stop is read, nothing is
    /// saved after a refusal, and an action that was already done changes nothing.
    /// </summary>
    private static async Task<Results<Ok<StopResult>, ProblemHttpResult>> ActAsync(
        HttpContext http, ThiyabiDb db, TimeProvider time, Guid stopId, string? type, DateTimeOffset? occurredAt,
        Func<Moment, Task<ProblemHttpResult?>> act, CancellationToken cancellationToken)
    {
        if (occurredAt is null)
        {
            return Invalid(new() { ["occurredAt"] = ["required"] });
        }

        var now = time.GetUtcNow();
        var driverId = Sessions.UserId(http.User);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var orderId = await db.Stops.Where(s => s.Id == stopId && s.DriverId == driverId).Select(s => (Guid?)s.OrderId)
            .SingleOrDefaultAsync(cancellationToken);
        if (orderId is null || await OrderMoves.LockAsync(db, orderId.Value, cancellationToken) is not { } order)
        {
            return Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such stop");
        }

        var stop = await db.Stops.SingleAsync(s => s.Id == stopId, cancellationToken);
        if ((type is not null && stop.Type != type) || stop.Status == "cancelled")
        {
            return NotNow();
        }

        if (!Finished.Contains(stop.Status))
        {
            var moment = new Moment(
                db, order, stop, new Actor(ActorKind.Driver, driverId), Between(LastStep(order), occurredAt.Value, now), now,
                Late: now - occurredAt.Value > Live);
            if (await act(moment) is { } refusal)
            {
                return refusal; // the transaction ends without a commit
            }

            await db.SaveChangesAsync(cancellationToken);
        }

        var result = await Rounds.ResultAsync(db, stop, Rounds.LanguageOf(http.Request), now, cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(result);
    }

    /// <summary>
    /// The customer agreed to an earlier visit, or the laundry was ready before the promised day. Once the driver sets off,
    /// both ends of the mission are in the round of today. At a pickup the customer's code still proves it.
    /// </summary>
    private static async Task BringToTodayAsync(Moment moment, CancellationToken cancellationToken)
    {
        var wayBack = moment.Stop.Type is StopType.Collect or StopType.Delivery;
        var (db, orderId, driverId, today) = (moment.Db, moment.Order.Id, moment.Stop.DriverId, RoundPlanner.Today(moment.Now));
        var early = await db.Stops
            .Where(s => s.OrderId == orderId && s.DriverId == driverId && s.Day > today
                && (s.Type == StopType.Collect || s.Type == StopType.Delivery) == wayBack && s.Status != "failed" && s.Status != "cancelled")
            .OrderBy(s => s.Type == StopType.Delivery || s.Type == StopType.Dropoff).ToListAsync(cancellationToken);
        if (early.Count == 0)
        {
            return;
        }

        await db.Database.ExecuteSqlInterpolatedAsync($"select 1 from drivers where user_id = {driverId} for update", cancellationToken);
        foreach (var stop in early)
        {
            stop.Day = today;
        }

        await db.SaveChangesAsync(cancellationToken);
        await RoundPlanner.InsertAsync(db, driverId, today, early.ConvertAll(s => s.Id), cancellationToken);
    }

    /// <summary>
    /// One trip to a laundry is for all its bags: what he can leave there or take there sets off, and arrives, together.
    /// Each row changes only if it still waits, whatever happens to its order meanwhile.
    /// </summary>
    private static async Task WithTheVisitAsync(Moment moment, CancellationToken cancellationToken)
    {
        var (db, stop, today) = (moment.Db, moment.Stop, RoundPlanner.Today(moment.Now));
        if (!Rounds.AtLaundry(stop.Type))
        {
            return;
        }

        var others = db.Stops.Where(s => s.DriverId == stop.DriverId && s.Id != stop.Id && s.Day <= today
            && s.Order.LaundryId == moment.Order.LaundryId
            && ((s.Type == StopType.Dropoff && s.Order.Status == OrderStatus.PickedUp)
                || (s.Type == StopType.Collect && s.Order.Status == OrderStatus.Ready && !s.Order.OnHold)));
        var at = moment.At.UtcDateTime;
        if (stop.Status == "en_route")
        {
            await others.Where(s => s.Status == "pending").ExecuteUpdateAsync(
                set => set.SetProperty(s => s.Status, "en_route").SetProperty(s => s.StartedAt, at), cancellationToken);
        }
        else
        {
            await others.Where(s => s.Status == "pending" || s.Status == "en_route").ExecuteUpdateAsync(
                set => set.SetProperty(s => s.Status, "arrived").SetProperty(s => s.StartedAt, s => s.StartedAt ?? at)
                    .SetProperty(s => s.ArrivedAt, at), cancellationToken);
        }
    }

    /// <summary>The laundry reads out one code for everything that leaves today: the code of any of these orders.</summary>
    private static Task<bool> IsCodeOfVisitAsync(Moment moment, string code, CancellationToken cancellationToken)
    {
        var today = RoundPlanner.Today(moment.Now);
        var since = moment.Now.UtcDateTime.AddHours(-12);
        return moment.Db.Stops.AnyAsync(
            s => s.Type == StopType.Collect && s.Order.LaundryId == moment.Order.LaundryId
                && s.Order.LaundryCode == code && s.Day <= today
                && (s.Status == "pending" || s.Status == "en_route" || s.Status == "arrived" || (s.Status == "done" && s.FinishedAt > since)),
            cancellationToken);
    }

    /// <summary>The bags of a delivery that failed wait at the office: setting off again takes them along.</summary>
    private static async Task<bool> TakeFromOfficeAsync(Moment moment, CancellationToken cancellationToken)
    {
        if (await moment.Db.OrderBags.AnyAsync(b => b.OrderId == moment.Order.Id && b.HeldBy == "laundry", cancellationToken)
            || !moment.Move(OrderStatus.OutForDelivery))
        {
            return false;
        }

        await GiveBagsAsync(moment.Db, moment.Order.Id, "driver", cancellationToken);
        return true;
    }

    internal static Task<int> GiveBagsAsync(ThiyabiDb db, Guid orderId, string holder, CancellationToken cancellationToken) =>
        db.OrderBags.Where(b => b.OrderId == orderId).ExecuteUpdateAsync(set => set.SetProperty(b => b.HeldBy, holder), cancellationToken);

    internal static async Task<bool> HoldsAsync(ThiyabiDb db, Guid orderId, string holder, List<char> letters, CancellationToken cancellationToken) =>
        (await db.OrderBags.Where(b => b.OrderId == orderId && b.HeldBy == holder).Select(b => b.Letter).ToListAsync(cancellationToken))
            .Order().SequenceEqual(letters);

    private static void Finish(Moment moment, string status)
    {
        moment.Stop.Status = status;
        moment.Stop.FinishedAt = moment.At.UtcDateTime;
    }

    /// <summary>A phone's clock can be wrong: an action never happened in the future, nor before the step it follows.</summary>
    private static DateTimeOffset Between(DateTimeOffset earliest, DateTimeOffset at, DateTimeOffset now) =>
        at > now ? now : at < earliest ? earliest : at;

    private static DateTimeOffset LastStep(Order order) => new(
        new[] { order.PlacedAt, order.DispatchedAt, order.PickedUpAt, order.AtLaundryAt, order.CountedAt, order.ReadyAt, order.OutAt }.Max()!.Value,
        TimeSpan.Zero);

    /// <summary>Sorted, each once, A to T. Null when they are not.</summary>
    internal static List<char>? Letters(List<string>? letters) =>
        letters is { Count: >= 1 and <= 20 } && letters.All(l => l is { Length: 1 } && l[0] is >= 'A' and <= 'T') && letters.Distinct().Count() == letters.Count
            ? [.. letters.Select(l => l[0]).Order()]
            : null;

    private static bool IsCode(string? code) => code?.Length == 4 && code.All(char.IsAsciiDigit);

    private static Task<ProblemHttpResult?> Answer(ProblemHttpResult? refusal) => Task.FromResult(refusal);

    private static ProblemHttpResult NotNow() =>
        Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.InvalidTransition, "The order is not waiting for this");

    private static ProblemHttpResult WrongCode() =>
        Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.CodeWrong, "Not the code of this order");

    private static ProblemHttpResult WrongBags() =>
        Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.BagsMismatch, "Not the bags of this order");

    private static ProblemHttpResult ReferenceUsed() =>
        Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.ReferenceUsed, "This transfer already paid an order");

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
}
