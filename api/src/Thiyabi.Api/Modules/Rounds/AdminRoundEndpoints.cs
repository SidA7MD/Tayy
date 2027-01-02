using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Rounds;

/// <summary>Contract: RoundOrder.</summary>
public sealed record RoundOrder(List<Guid>? StopIds, int? Version);

/// <summary>Contract: DeliveryInput.</summary>
public sealed record DeliveryInput(Guid? DriverId, DateOnly? Day);

/// <summary>getAdminRound, reorderRound and planDelivery: dispatch sees a driver's day and arranges it.</summary>
public static class AdminRoundEndpoints
{
    public static RouteGroupBuilder MapAdminRounds(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/rounds/{driverId:guid}/{day}", GetRound).WithName("getAdminRound").RequirePermission(Permissions.OrdersDispatch);
        adminApi.MapPut("/rounds/{driverId:guid}/{day}", Reorder).WithName("reorderRound").RequirePermission(Permissions.OrdersDispatch);
        adminApi.MapPost("/rounds/{driverId:guid}/{day}/arrange", Arrange).WithName("arrangeRound").RequirePermission(Permissions.OrdersDispatch);
        adminApi.MapPost("/orders/{orderId:guid}/delivery", PlanDelivery).WithName("planDelivery")
            .RequirePermission(Permissions.OrdersDispatch).WithIdempotency();
        return adminApi;
    }

    private static async Task<Results<Ok<Round>, ProblemHttpResult>> GetRound(
        Guid driverId, DateOnly day, HttpRequest request, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken) =>
        await IsDriverAsync(db, driverId, cancellationToken)
            ? TypedResults.Ok(await Rounds.ReadAsync(db, driverId, day, Rounds.LanguageOf(request, "fr"), time.GetUtcNow(), cancellationToken))
            : Missing("No such driver");

    /// <summary>All the stops of the round in their new order. What was left from other days now belongs to this one.</summary>
    private static async Task<Results<Ok<Round>, ProblemHttpResult>> Reorder(
        Guid driverId, DateOnly day, RoundOrder body, HttpRequest request, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (!await IsDriverAsync(db, driverId, cancellationToken))
        {
            return Missing("No such driver");
        }

        if (body.StopIds is null || body.Version is null)
        {
            return Invalid(new() { [body.StopIds is null ? "stopIds" : "version"] = ["required"] });
        }

        var now = time.GetUtcNow();
        var language = Rounds.LanguageOf(request, "fr");
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        await db.Database.ExecuteSqlInterpolatedAsync($"select 1 from drivers where user_id = {driverId} for update", cancellationToken);
        var round = await Rounds.ReadAsync(db, driverId, day, language, now, cancellationToken);
        if (round.Version != body.Version)
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.RoundChanged, "The round changed, load it again");
        }

        var known = round.Stops.ToDictionary(s => s.Id);
        if (body.StopIds.Count != known.Count || body.StopIds.Distinct().Count() != known.Count || !body.StopIds.All(known.ContainsKey))
        {
            return Invalid(new() { ["stopIds"] = ["all_stops_once"] });
        }

        // Bags cannot be left before they are collected.
        var places = body.StopIds.Select((id, i) => (known[id].OrderCode, known[id].Type, Place: i)).ToList();
        if (places.Any(first => places.Any(then => then.OrderCode == first.OrderCode && then.Place < first.Place
            && ((first.Type == StopType.Pickup && then.Type == StopType.Dropoff)
                || (first.Type == StopType.Collect && then.Type == StopType.Delivery)))))
        {
            return Invalid(new() { ["stopIds"] = ["wrong_sequence"] });
        }

        var rows = await db.Stops.Where(s => body.StopIds.Contains(s.Id)).ToListAsync(cancellationToken);
        foreach (var row in rows)
        {
            row.Day = day;
            row.Position = body.StopIds.IndexOf(row.Id) + 1;
        }

        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(await Rounds.ReadAsync(db, driverId, day, language, now, cancellationToken));
    }

    /// <summary>The whole round again, in one trip and the shortest way.</summary>
    private static async Task<Results<Ok<Round>, ProblemHttpResult>> Arrange(
        Guid driverId, DateOnly day, HttpRequest request, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (!await IsDriverAsync(db, driverId, cancellationToken))
        {
            return Missing("No such driver");
        }

        var now = time.GetUtcNow();
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        await RoundPlanner.ArrangeAsync(db, driverId, day, now, cancellationToken);
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(await Rounds.ReadAsync(db, driverId, day, Rounds.LanguageOf(request, "fr"), now, cancellationToken));
    }

    private static async Task<Results<Ok<AdminOrder>, ProblemHttpResult>> PlanDelivery(
        Guid orderId, DeliveryInput body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var now = time.GetUtcNow();
        var driver = await db.Drivers.AsNoTracking().Where(d => d.UserId == body.DriverId && d.User.Status != "deleted")
            .Select(d => new { d.UserId, d.User.FullName, d.User.Status }).SingleOrDefaultAsync(cancellationToken);
        var errors = new Dictionary<string, string[]>();
        if (driver is null) errors["driverId"] = ["unknown"];
        if (body.Day is null || body.Day < RoundPlanner.Today(now)) errors["day"] = ["not_in_past"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var order = await OrderMoves.LockAsync(db, orderId, cancellationToken);
        if (order is null)
        {
            return Missing("No such order");
        }

        if (driver!.Status == "blocked")
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.DriverBlocked, "This driver is blocked");
        }

        if (!await RoundPlanner.TryPlanWayBackAsync(db, order, driver.UserId, body.Day!.Value, now, cancellationToken))
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.InvalidTransition, "Not ready, or a driver is on the way");
        }

        order.OnHold = false; // dispatch has looked at it
        OrderMoves.AddNote(db, order, "delivery_planned", new Actor(ActorKind.Admin, Sessions.UserId(user)), now,
            new { driver = driver.FullName, day = body.Day });
        await db.SaveChangesAsync(cancellationToken);
        await OrderIssues.CloseAsync(db, orderId, everything: false, now, cancellationToken);
        await LateAlerts.CatchUpAsync(db, orderId, now, cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok((await AdminOrders.ReadAsync(db, orderId, user, now, cancellationToken))!);
    }

    private static Task<bool> IsDriverAsync(ThiyabiDb db, Guid driverId, CancellationToken cancellationToken) =>
        db.Drivers.AnyAsync(d => d.UserId == driverId && d.User.Status != "deleted", cancellationToken);

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);

    private static ProblemHttpResult Missing(string title) => Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, title);
}
