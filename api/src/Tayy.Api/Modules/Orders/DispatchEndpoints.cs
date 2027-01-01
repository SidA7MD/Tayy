using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Tayy.Api.Infrastructure.Auth;
using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Infrastructure.Database.Entities;
using Tayy.Api.Infrastructure.Errors;
using Tayy.Api.Infrastructure.Idempotency;
using Tayy.Api.Modules.Partners;
using Tayy.Domain;

namespace Tayy.Api.Modules.Orders;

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

    private static async Task<Results<Ok<DispatchOptions>, ProblemHttpResult>> GetOptions(
        Guid orderId, TayyDb db, CancellationToken cancellationToken)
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
        Guid orderId, DispatchInput body, [FromHeader(Name = "If-Match")] string? version, ClaimsPrincipal user, TayyDb db, TimeProvider time,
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

        if (order.Status is not (OrderStatus.Placed or OrderStatus.Dispatched))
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

        order.LaundryId = laundry.Id;
        OrderMoves.TryMove(db, order, OrderStatus.Dispatched, new Actor(ActorKind.Admin, Sessions.UserId(user)), now,
            new { laundry = laundry.Name, driver = driver.FullName });
        await GiveToAsync(db, order, driver.UserId, now, cancellationToken);
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok((await AdminOrders.ReadAsync(db, orderId, user, now, cancellationToken))!);
    }

    /// <summary>The pickup and the drop-off, at the end of the driver's round of that day. The same driver keeps the stops as they are.</summary>
    private static async Task GiveToAsync(TayyDb db, Order order, Guid driverId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var live = await db.Stops.Where(s => s.OrderId == order.Id && s.Status != "failed" && s.Status != "cancelled").ToListAsync(cancellationToken);
        if (live.Count == 2 && live.All(s => s.DriverId == driverId))
        {
            return;
        }

        // Before the new ones: the database allows one live stop of each kind.
        foreach (var stop in live)
        {
            stop.Status = "cancelled";
        }

        await db.SaveChangesAsync(cancellationToken);
        var day = DateOnly.FromDateTime(order.PickupFrom);
        var last = await db.Stops.Where(s => s.DriverId == driverId && s.Day == day).MaxAsync(s => (int?)s.Position, cancellationToken) ?? 0;
        db.Stops.Add(new Stop
        {
            Id = Guid.CreateVersion7(now),
            OrderId = order.Id,
            DriverId = driverId,
            Type = "pickup",
            Day = day,
            Position = last + 1,
            Status = "pending",
            WindowFrom = order.PickupFrom,
            WindowTo = order.PickupTo,
            Attempt = 1,
        });
        db.Stops.Add(new Stop
        {
            Id = Guid.CreateVersion7(now),
            OrderId = order.Id,
            DriverId = driverId,
            Type = "laundry_dropoff",
            Day = day,
            Position = last + 2,
            Status = "pending",
            Attempt = 1,
        });
    }

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);

    private static ProblemHttpResult Missing() =>
        Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such order");
}
