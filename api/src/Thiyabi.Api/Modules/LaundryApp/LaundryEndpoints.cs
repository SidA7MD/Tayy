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
using Thiyabi.Api.Modules.Evening;
using Thiyabi.Api.Modules.Files;
using Thiyabi.Api.Modules.Finance;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Api.Modules.Partners;
using Thiyabi.Api.Modules.Public;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Domain;
using Issue = Thiyabi.Api.Modules.Orders.Issue;

namespace Thiyabi.Api.Modules.LaundryApp;

/// <summary>Contract: LaundryMe.</summary>
public sealed record LaundryMe(Guid Id, Name Name, bool AcceptingJobs, int DailyCapacity, int LoadToday, DateTime? WarnAt, DateTime? VisitAt);

/// <summary>Contract: Availability.</summary>
public sealed record Availability(bool? AcceptingJobs);

/// <summary>Contract: ReceiveInput.</summary>
public sealed record ReceiveInput(List<string>? BagLetters);

/// <summary>Contract: CountInput.</summary>
public sealed record CountInput(List<ItemInput>? Items, string? Note);

/// <summary>
/// The laundry app: receive the bags, count the pieces, say when they are ready. An action that was already done answers
/// with the job as it is, and an order of another laundry does not exist.
/// </summary>
public static class LaundryEndpoints
{
    public static RouteGroupBuilder MapLaundryApp(this RouteGroupBuilder laundryApi)
    {
        laundryApi.MapGet("/me", GetLaundry).WithName("getLaundry");
        laundryApi.MapPut("/availability", SetAvailability).WithName("setAvailability");
        laundryApi.MapGet("/jobs", ListJobs).WithName("listJobs");
        var job = laundryApi.MapGroup("/jobs/{orderId:guid}");
        job.MapGet("", GetJob).WithName("getJob");
        job.MapPost("/receive", Receive).WithName("receiveJob").WithIdempotency();
        job.MapPost("/count", Count).WithName("countJob").WithIdempotency();
        job.MapPost("/ready", Ready).WithName("readyJob").WithIdempotency();
        job.MapPost("/issues", ReportIssue).WithName("laundryIssue").WithIdempotency();
        return laundryApi;
    }

    private static async Task<Ok<LaundryMe>> GetLaundry(
        ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken) =>
        TypedResults.Ok(await MeAsync(db, await LaundryOfAsync(db, user, cancellationToken), time.GetUtcNow(), cancellationToken));

    /// <summary>Too much work today: no new orders until the laundry says so again. Those already sent stay.</summary>
    private static async Task<Results<Ok<LaundryMe>, ProblemHttpResult>> SetAvailability(
        Availability body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (body.AcceptingJobs is not { } accepting)
        {
            return Invalid(new() { ["acceptingJobs"] = ["required"] });
        }

        var id = await LaundryOfAsync(db, http.User, cancellationToken);
        var row = await db.Laundries.SingleAsync(l => l.Id == id, cancellationToken);
        if (row.AcceptingJobs != accepting)
        {
            row.AcceptingJobs = accepting;
            Audit.Add(db, http, time.GetUtcNow(), "laundry.availability", "laundry", id, new { acceptingJobs = !accepting }, new { acceptingJobs = accepting });
            await db.SaveChangesAsync(cancellationToken);
        }

        return TypedResults.Ok(await MeAsync(db, id, time.GetUtcNow(), cancellationToken));
    }

    private static async Task<Results<Ok<List<LaundryJob>>, ProblemHttpResult>> ListJobs(
        string? state, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (state is not (null or LaundryJobs.Incoming or LaundryJobs.ToCount or LaundryJobs.Washing or LaundryJobs.Ready or LaundryJobs.Collected))
        {
            return Invalid(new() { ["state"] = ["unknown"] });
        }

        var laundryId = await LaundryOfAsync(db, user, cancellationToken);
        return TypedResults.Ok(await LaundryJobs.ListAsync(db, laundryId, state, time.GetUtcNow(), cancellationToken));
    }

    private static async Task<Results<Ok<LaundryJob>, ProblemHttpResult>> GetJob(
        Guid orderId, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var laundryId = await LaundryOfAsync(db, user, cancellationToken);
        return await LaundryJobs.OneAsync(db, laundryId, orderId, time.GetUtcNow(), cancellationToken) is { } job ? TypedResults.Ok(job) : Missing();
    }

    /// <summary>The bags are the laundry's from now on. The driver's drop-off ends with it, even if he forgot to tap.</summary>
    private static async Task<Results<Ok<LaundryJob>, ProblemHttpResult>> Receive(
        Guid orderId, ReceiveInput body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (StopEndpoints.Letters(body.BagLetters) is not { } letters)
        {
            return Invalid(new() { ["bagLetters"] = ["letters:A-T"] });
        }

        return await ActAsync(orderId, user, db, time, async (order, actor, now) =>
        {
            if (OrderStatus.IsAtLeast(order.Status, OrderStatus.AtLaundry))
            {
                return null;
            }

            if (order.Status != OrderStatus.PickedUp)
            {
                return NotNow(); // the driver has not sealed the bags, or his phone has not said so yet
            }

            if (!await StopEndpoints.HoldsAsync(db, orderId, "driver", letters, cancellationToken))
            {
                return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.BagsMismatch, "Not the bags of this order");
            }

            if (!OrderMoves.TryMove(db, order, OrderStatus.AtLaundry, actor, now, new { bags = letters.Count }))
            {
                return NotNow();
            }

            await StopEndpoints.GiveBagsAsync(db, orderId, "laundry", cancellationToken);
            var at = now.UtcDateTime;
            await db.Stops
                .Where(s => s.OrderId == orderId && s.Type == StopType.Dropoff && s.Status != "done" && s.Status != "failed" && s.Status != "cancelled")
                .ExecuteUpdateAsync(set => set.SetProperty(s => s.Status, "done").SetProperty(s => s.FinishedAt, s => s.FinishedAt ?? at), cancellationToken);
            return null;
        }, cancellationToken);
    }

    /// <summary>The final price, at the prices copied on the order. It can be corrected for 15 minutes.</summary>
    private static async Task<Results<Ok<LaundryJob>, ProblemHttpResult>> Count(
        Guid orderId, CountInput body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var note = string.IsNullOrWhiteSpace(body.Note) ? null : body.Note.Trim();
        if (note?.Length > 500)
        {
            return Invalid(new() { ["note"] = ["length:0-500"] });
        }

        if (body.Items is null || body.Items.All(i => i?.Quantity is 0))
        {
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.CountEmpty, "Count at least one piece");
        }

        return await ActAsync(orderId, user, db, time, async (order, actor, now) =>
        {
            var correcting = order.Status == OrderStatus.Washing;
            if (OrderStatus.IsAtLeast(order.Status, OrderStatus.Ready) || (correcting && order.CountedAt + LaundryJobs.Correctable < now.UtcDateTime))
            {
                return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.CountLocked, "Only the team can change the count now");
            }

            if (order.OnHold || !(correcting || order.Status == OrderStatus.AtLaundry))
            {
                return NotNow();
            }

            if (await OrderCounts.ApplyAsync(db, order, body.Items, cancellationToken) is { } wrong)
            {
                return Invalid(new() { ["items"] = [wrong] });
            }

            var data = new { pieces = body.Items.Sum(i => i?.Quantity ?? 0), note };
            if (correcting)
            {
                OrderMoves.AddNote(db, order, "count_corrected", actor, now, data);
            }
            else if (!OrderMoves.TryMove(db, order, OrderStatus.Washing, actor, now, data))
            {
                return NotNow();
            }

            await FlagSurpriseAsync(db, order, actor, now, cancellationToken);
            return null;
        }, cancellationToken);
    }

    /// <summary>The laundry has earned its price, and the way back joins a driver's round.</summary>
    private static Task<Results<Ok<LaundryJob>, ProblemHttpResult>> Ready(
        Guid orderId, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken) =>
        ActAsync(orderId, user, db, time, async (order, actor, now) =>
        {
            if (OrderStatus.IsAtLeast(order.Status, OrderStatus.Ready))
            {
                return null;
            }

            if (!OrderMoves.TryMove(db, order, OrderStatus.Ready, actor, now))
            {
                return NotNow();
            }

            await Ledger.PostLaundryEarnedAsync(db, order, actor.UserId, now, cancellationToken);
            await RoundPlanner.PlanWayBackAsync(db, order, now, cancellationToken);
            return null;
        }, cancellationToken);

    /// <summary>A stain or a tear, seen before washing, protects the laundry. Wrong bags stop the order until the team has looked.</summary>
    private static async Task<Results<Created<Issue>, ProblemHttpResult>> ReportIssue(
        Guid orderId, IssueInput body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (OrderIssues.Check(body) is { } refusal)
        {
            return refusal;
        }

        var now = time.GetUtcNow();
        var actor = new Actor(ActorKind.Laundry, Sessions.UserId(user));
        var laundryId = await LaundryOfAsync(db, user, cancellationToken);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        if (await OrderMoves.LockAsync(db, orderId, cancellationToken) is not { } order || order.LaundryId != laundryId
            || !OrderStatus.IsAtLeast(order.Status, OrderStatus.PickedUp))
        {
            return Missing();
        }

        if (await FileEndpoints.TakeAsync(db, body.FileIds, actor.UserId, now, cancellationToken) is not { } photos)
        {
            return Invalid(new() { ["fileIds"] = ["unknown"] });
        }

        var blocks = body.Type == "wrong_bag" && !OrderStatus.IsAtLeast(order.Status, OrderStatus.Washing);
        var issue = OrderIssues.Add(db, order, actor, body.Type!, body.Description!.Trim(), body.Pieces, blocks, photos, now);
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Created((string?)null, OrderIssues.ToContract(issue, order));
    }

    /// <summary>
    /// The same frame for every action: the order is locked and is this laundry's, nothing is saved after a refusal, and the
    /// answer is the job as it is then.
    /// </summary>
    private static async Task<Results<Ok<LaundryJob>, ProblemHttpResult>> ActAsync(
        Guid orderId, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, Func<Order, Actor, DateTimeOffset, Task<ProblemHttpResult?>> act,
        CancellationToken cancellationToken)
    {
        var now = time.GetUtcNow();
        var laundryId = await LaundryOfAsync(db, user, cancellationToken);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        if (await OrderMoves.LockAsync(db, orderId, cancellationToken) is not { } order || order.LaundryId != laundryId
            || order.Status is OrderStatus.Placed or OrderStatus.Cancelled)
        {
            return Missing();
        }

        if (await act(order, new Actor(ActorKind.Laundry, Sessions.UserId(user)), now) is { } refusal)
        {
            return refusal; // the transaction ends without a commit
        }

        await db.SaveChangesAsync(cancellationToken);
        var job = await LaundryJobs.OneAsync(db, laundryId, orderId, now, cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(job!);
    }

    /// <summary>More than 20% over the estimate: support sees it before the customer calls.</summary>
    private static async Task FlagSurpriseAsync(ThiyabiDb db, Order order, Actor actor, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var total = checked(order.ItemsTotal!.Value + order.DeliveryFee - order.Discount + order.Adjustment);
        if (order.EstimatedTotal is not > 0 || total * 5L <= order.EstimatedTotal.Value * 6L
            || await db.Issues.AnyAsync(i => i.OrderId == order.Id && i.Type == "price" && i.Source == OrderIssues.BySystem, cancellationToken))
        {
            return;
        }

        OrderIssues.Add(db, order, actor, "price", $"over_estimate:{order.EstimatedTotal}:{total}", null, blocks: false, [], now, OrderIssues.BySystem);
    }

    private static Task<Guid> LaundryOfAsync(ThiyabiDb db, ClaimsPrincipal user, CancellationToken cancellationToken)
    {
        var userId = Sessions.UserId(user);
        return db.LaundryUsers.Where(u => u.UserId == userId).Select(u => u.LaundryId).SingleAsync(cancellationToken);
    }

    /// <summary>A laundry that the team has paused gets nothing, whatever its own switch says.</summary>
    private static async Task<LaundryMe> MeAsync(ThiyabiDb db, Guid laundryId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var load = await LaundryLoads.OneAsync(db, laundryId, cancellationToken);
        var name = await db.Laundries.Where(l => l.Id == laundryId).Select(l => new Name(l.NameAr, l.NameFr)).SingleAsync(cancellationToken);
        var plan = await EveningPlan.LoadAsync(db, cancellationToken);
        var today = RoundPlanner.Today(now);
        return new LaundryMe(
            laundryId, name, load.AcceptingJobs, load.Capacity, load.Load, plan is null ? null : EveningPlan.On(today, plan.WarnAt),
            plan is null ? null : EveningPlan.On(today, plan.CollectUntil));
    }

    private static ProblemHttpResult Missing() =>
        Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such job");

    private static ProblemHttpResult NotNow() =>
        Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.InvalidTransition, "The order is not waiting for this");

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
}
