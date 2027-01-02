using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Api.Modules.Partners;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>Contract: DriverOption.</summary>
public sealed record DriverOption(Guid Id, string Name, bool OnDuty, int StopsThatDay, bool ServesZone);

/// <summary>Contract: DispatchOptions, best first.</summary>
public sealed record DispatchOptions(List<LaundryLoad> Laundries, List<DriverOption> Drivers, int PiecesExpected);

/// <summary>Contract: DispatchInput.</summary>
public sealed record DispatchInput(Guid? LaundryId, Guid? DriverId, bool? AcceptOverCapacity);

/// <summary>getDispatchOptions and dispatchOrder: "Envoyer à la laverie", in two clicks.</summary>
public static class DispatchEndpoints
{
    public static RouteGroupBuilder MapDispatch(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/orders/{orderId:guid}/dispatch-options", GetOptions).WithName("getDispatchOptions")
            .RequirePermission(Permissions.OrdersDispatch);
        adminApi.MapPost("/orders/{orderId:guid}/dispatch", Dispatch).WithName("dispatchOrder")
            .RequirePermission(Permissions.OrdersDispatch).WithIdempotency();
        return adminApi;
    }

    /// <summary>Until the driver sets off, and again when a laundry did not take the bags: the driver keeps them meanwhile.</summary>
    public static bool MayDispatch(string status, IEnumerable<Stop> stops) =>
        status is OrderStatus.Placed or OrderStatus.Dispatched
        || (status == OrderStatus.PickedUp && !stops.Any(s => s.Type == StopType.Dropoff && s.Status is not ("failed" or "cancelled")));

    private static async Task<Results<Ok<DispatchOptions>, ProblemHttpResult>> GetOptions(
        Guid orderId, ThiyabiDb db, CancellationToken cancellationToken)
    {
        var order = await db.Orders.AsNoTracking().Where(o => o.Id == orderId)
            .Select(o => new { o.ZoneId, o.PickupFrom }).SingleOrDefaultAsync(cancellationToken);
        if (order is null)
        {
            return Missing();
        }

        var pieces = await LaundryLoads.ExpectedAsync(db, orderId, cancellationToken);
        var day = DateOnly.FromDateTime(order.PickupFrom);
        var drivers = await db.Drivers.AsNoTracking().Where(d => d.User.Status == "active")
            .Select(d => new DriverOption(
                d.UserId, d.User.FullName, d.OnDuty,
                d.Stops.Count(s => s.Day == day && s.OrderId != orderId && s.Status != "failed" && s.Status != "cancelled"),
                d.Zones.Any(z => z.Id == order.ZoneId)))
            .ToListAsync(cancellationToken);
        return TypedResults.Ok(new DispatchOptions(
            await LaundryLoads.BestFirstAsync(db, orderId, pieces, cancellationToken),
            [
                .. drivers.OrderByDescending(d => d.ServesZone).ThenByDescending(d => d.OnDuty).ThenBy(d => d.StopsThatDay)
                    .ThenBy(d => d.Name, StringComparer.Ordinal),
            ],
            pieces));
    }

    /// <summary>Sends an order, or changes the laundry or the driver until the driver sets off.</summary>
    private static async Task<Results<Ok<AdminOrder>, ProblemHttpResult>> Dispatch(
        Guid orderId, DispatchInput body, [FromHeader(Name = "If-Match")] string? version, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(version))
        {
            return Invalid(new() { ["If-Match"] = ["required"] });
        }

        var now = time.GetUtcNow();
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var order = await OrderMoves.LockAsync(db, orderId, cancellationToken);
        if (order is null)
        {
            return Missing();
        }

        if (await AdminOrders.VersionAsync(db, orderId, cancellationToken) != version.Trim().Trim('"'))
        {
            return Problems.Refuse(StatusCodes.Status412PreconditionFailed, ErrorCodes.VersionConflict, "Someone changed the order");
        }

        if (!MayDispatch(order.Status, await db.Stops.Where(s => s.OrderId == orderId).ToListAsync(cancellationToken)))
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.InvalidTransition, "The driver has set off");
        }

        // Two orders sent at once to one laundry, or to one driver, wait for each other: each sees the load the other left.
        await db.Database.ExecuteSqlInterpolatedAsync($"select 1 from laundries where id = {body.LaundryId} for update", cancellationToken);
        await db.Database.ExecuteSqlInterpolatedAsync($"select 1 from drivers where user_id = {body.DriverId} for update", cancellationToken);
        var pieces = await LaundryLoads.ExpectedAsync(db, orderId, cancellationToken);
        var laundry = (await LaundryLoads.BestFirstAsync(db, orderId, pieces, cancellationToken)).SingleOrDefault(l => l.Id == body.LaundryId);
        var driver = await db.Drivers.AsNoTracking().Where(d => d.UserId == body.DriverId && d.User.Status != "deleted")
            .Select(d => new { d.UserId, d.User.FullName, d.User.Status }).SingleOrDefaultAsync(cancellationToken);
        var errors = new Dictionary<string, string[]>();
        if (laundry is null) errors["laundryId"] = ["unknown"];
        if (driver is null) errors["driverId"] = ["unknown"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        if (driver!.Status == "blocked")
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.DriverBlocked, "This driver is blocked");
        }

        if (!laundry!.AcceptingJobs)
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.LaundryPaused, "This laundry takes no new jobs");
        }

        if (laundry.Load + pieces > laundry.Capacity && body.AcceptOverCapacity != true)
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.LaundryOverCapacity, "More pieces than it can wash in a day");
        }

        await SendAsync(db, order, laundry, (driver.UserId, driver.FullName), new Actor(ActorKind.Admin, Sessions.UserId(user)), false, now, cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok((await AdminOrders.ReadAsync(db, orderId, user, now, cancellationToken))!);
    }

    /// <summary>Gives a locked order its laundry and its driver. What is checked before is the caller's.</summary>
    internal static async Task SendAsync(
        ThiyabiDb db, Order order, LaundryLoad laundry, (Guid Id, string Name) driver, Actor actor, bool byItself, DateTimeOffset now,
        CancellationToken cancellationToken)
    {
        order.LaundryId = laundry.Id;
        order.OnHold = false; // dispatch has looked at it
        object choice = byItself
            ? new { laundry = laundry.Name, driver = driver.Name, auto = true }
            : new { laundry = laundry.Name, driver = driver.Name };
        if (order.Status == OrderStatus.PickedUp)
        {
            OrderMoves.AddNote(db, order, "laundry_changed", actor, now, choice);
        }
        else
        {
            OrderMoves.TryMove(db, order, OrderStatus.Dispatched, actor, now, choice);
        }

        await RoundPlanner.PlanPickupAsync(db, order, driver.Id, now, cancellationToken);
        await db.SaveChangesAsync(cancellationToken);
        await OrderIssues.CloseAsync(db, order.Id, everything: false, now, cancellationToken);
        await LateAlerts.CatchUpAsync(db, order.Id, now, cancellationToken);
    }

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);

    private static ProblemHttpResult Missing() =>
        Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such order");
}
