using System.Globalization;
using System.Security.Claims;
using System.Text.Json;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>Contract: ReleaseInput.</summary>
public sealed record ReleaseInput(string? Note);

/// <summary>Contract: AdminOrderRowPage.</summary>
public sealed record AdminOrderRowPage(List<AdminOrderRow> Items, string? NextCursor);

/// <summary>listAdminOrders, getAdminOrder, listOrderEvents, updateAdminOrder and cancelAdminOrder. PhoneOrders has createAdminOrder.</summary>
public static class AdminOrderEndpoints
{
    public static RouteGroupBuilder MapAdminOrders(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/orders", ListOrders).WithName("listAdminOrders").RequirePermission(Permissions.OrdersRead);
        adminApi.MapGet("/orders/{orderId:guid}", GetOrder).WithName("getAdminOrder").RequirePermission(Permissions.OrdersRead);
        adminApi.MapPost("/orders", PhoneOrders.CreateOrder).WithName("createAdminOrder").RequirePermission(Permissions.OrdersCreate).WithIdempotency();
        adminApi.MapPatch("/orders/{orderId:guid}", UpdateOrder).WithName("updateAdminOrder").RequirePermission(Permissions.OrdersCreate);
        adminApi.MapGet("/orders/{orderId:guid}/events", ListEvents).WithName("listOrderEvents").RequirePermission(Permissions.OrdersRead);
        adminApi.MapPost("/orders/{orderId:guid}/cancel", CancelOrder).WithName("cancelAdminOrder")
            .RequirePermission(Permissions.OrdersCancelBeforePickup).WithIdempotency();
        adminApi.MapPost("/orders/{orderId:guid}/release", ReleaseOrder).WithName("releaseOrder")
            .RequirePermission(Permissions.OrdersDispatch).WithIdempotency();
        return adminApi;
    }

    /// <summary>Newest first. The cursor is the number of the last order shown.</summary>
    private static async Task<Results<Ok<AdminOrderRowPage>, ProblemHttpResult>> ListOrders(
        DateOnly? day, string? status, Guid? laundryId, Guid? driverId, string? q, string? cursor, int? limit,
        ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var before = long.MaxValue;
        List<string> states = [.. status?.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries) ?? []];
        var search = q?.Trim();
        var errors = new Dictionary<string, string[]>();
        if (states.Any(s => s is not ("on_hold" or "late") && !OrderStatus.All.Contains(s))) errors["status"] = ["unknown"];
        if (search?.Length > 100) errors["q"] = ["length:0-100"];
        if (limit is < 1 or > 100) errors["limit"] = ["between:1-100"];
        if (cursor is not null && !long.TryParse(cursor, CultureInfo.InvariantCulture, out before)) errors["cursor"] = ["invalid"];
        if (errors.Count > 0)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
        }

        var now = time.GetUtcNow();
        var orders = db.Orders.AsNoTracking().Where(o => o.Number < before);
        if (states.Count > 0) orders = AdminOrders.WhereAny(orders, states, now);
        if (laundryId is not null) orders = orders.Where(o => o.LaundryId == laundryId);
        if (driverId is not null) orders = orders.Where(o => o.Stops.Any(s => s.DriverId == driverId && s.Status != "failed" && s.Status != "cancelled"));
        if (day is { } pickupDay)
        {
            var start = pickupDay.ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc);
            var end = start.AddDays(1);
            orders = orders.Where(o => o.PickupFrom >= start && o.PickupFrom < end);
        }

        if (!string.IsNullOrEmpty(search))
        {
            var pattern = "%" + search.Replace("\\", "\\\\").Replace("%", "\\%").Replace("_", "\\_") + "%";
            var digits = "%" + search.Replace(" ", "") + "%"; // "45 00 00 00" as people write it
            orders = orders.Where(o => EF.Functions.ILike(o.Code!, pattern) || EF.Functions.ILike(o.ContactName, pattern)
                || (search.Length >= 4 && EF.Functions.Like(o.ContactPhone, digits)));
        }

        var size = limit ?? 20;
        var items = await AdminOrders.Rows(orders.OrderByDescending(o => o.Number).Take(size + 1), now).ToListAsync(cancellationToken);
        if (items.Count <= size)
        {
            return TypedResults.Ok(new AdminOrderRowPage(items, null));
        }

        items.RemoveAt(size); // it only told us there is more
        return TypedResults.Ok(new AdminOrderRowPage(items, items[^1].Code["TY-".Length..]));
    }

    private static async Task<Results<Ok<AdminOrder>, ProblemHttpResult>> GetOrder(
        Guid orderId, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken) =>
        await AdminOrders.ReadAsync(db, orderId, user, time.GetUtcNow(), cancellationToken) is { } order
            ? TypedResults.Ok(order)
            : Missing();

    /// <summary>Oldest first.</summary>
    private static async Task<Results<Ok<List<OrderEvent>>, ProblemHttpResult>> ListEvents(
        Guid orderId, ThiyabiDb db, CancellationToken cancellationToken)
    {
        if (!await db.Orders.AnyAsync(o => o.Id == orderId, cancellationToken))
        {
            return Missing();
        }

        var rows = await db.OrderEvents.AsNoTracking().Include(e => e.Actor).Where(e => e.OrderId == orderId)
            .OrderBy(e => e.CreatedAt).ThenBy(e => e.Id).ToListAsync(cancellationToken);
        return TypedResults.Ok(rows.Select(e => new OrderEvent(
            e.Id, e.Type, e.FromStatus, e.ToStatus, e.Actor?.FullName ?? "Thiyabi", e.ActorKind,
            JsonSerializer.Deserialize<JsonElement>(e.Data), e.CreatedAt)).ToList());
    }

    /// <summary>Until the driver sets off, also on hold. Refused with 412 when someone changed the order since it was read.</summary>
    private static async Task<Results<Ok<AdminOrder>, ProblemHttpResult>> UpdateOrder(
        Guid orderId, OrderChange body, [FromHeader(Name = "If-Match")] string? version, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time,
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

        // Under the lock, so nobody changes it between this check and the save.
        if (await AdminOrders.VersionAsync(db, orderId, cancellationToken) != version.Trim().Trim('"'))
        {
            return Problems.Refuse(StatusCodes.Status412PreconditionFailed, ErrorCodes.VersionConflict, "Someone changed the order");
        }

        var actor = new Actor(ActorKind.Admin, Sessions.UserId(user));
        var (errors, result) = await OrderChanges.ApplyAsync(db, order, body, actor, now, cancellationToken);
        if (errors is not null)
        {
            return Invalid(errors);
        }

        switch (result)
        {
            case ChangeResult.Locked:
                return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.OrderLocked, "The driver has set off");
            case ChangeResult.SlotFull: // the contract gives this operation no code of its own for a window
                return Invalid(new() { ["slotId"] = ["full"] });
            case ChangeResult.SlotClosed:
                return Invalid(new() { ["slotId"] = ["closed"] });
        }

        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok((await AdminOrders.ReadAsync(db, orderId, user, now, cancellationToken))!);
    }

    private static async Task<Results<Ok<AdminOrder>, ProblemHttpResult>> CancelOrder(
        Guid orderId, ReasonInput body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (body.Check() is { } refusal)
        {
            return refusal;
        }

        var now = time.GetUtcNow();
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var order = await OrderMoves.LockAsync(db, orderId, cancellationToken);
        if (order is null)
        {
            return Missing();
        }

        if (order.Status == OrderStatus.Cancelled)
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.AlreadyCancelled, "Cancelled already");
        }

        if (!AdminOrders.MayCancel(user, order.Status))
        {
            return Problems.Refuse(StatusCodes.Status403Forbidden, ErrorCodes.Forbidden, "Only before the driver sets off");
        }

        var note = string.IsNullOrWhiteSpace(body.Note) ? null : body.Note.Trim();
        var actor = new Actor(ActorKind.Admin, Sessions.UserId(user));
        if (!await OrderMoves.TryCancelAsync(db, order, body.Reason!.Trim(), note, actor, now, cancellationToken))
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.OrderLocked, "The bags are collected already");
        }

        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok((await AdminOrders.ReadAsync(db, orderId, user, now, cancellationToken))!);
    }

    /// <summary>"Problem solved": the open problems close and an order on hold goes on from where it stopped.</summary>
    private static async Task<Results<Ok<AdminOrder>, ProblemHttpResult>> ReleaseOrder(
        Guid orderId, ReleaseInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var note = string.IsNullOrWhiteSpace(body.Note) ? null : body.Note.Trim();
        if (note?.Length > 300)
        {
            return Invalid(new() { ["note"] = ["length:0-300"] });
        }

        var now = time.GetUtcNow();
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var order = await OrderMoves.LockAsync(db, orderId, cancellationToken);
        if (order is null)
        {
            return Missing();
        }

        var closed = await OrderIssues.CloseAsync(db, orderId, everything: true, now, cancellationToken);
        if (closed > 0 || order.OnHold)
        {
            OrderMoves.AddNote(db, order, "released", new Actor(ActorKind.Admin, Sessions.UserId(http.User)), now, new { reason = note, problems = closed });
            Audit.Add(db, http, now, "order.released", "order", orderId, new { onHold = order.OnHold }, new { onHold = false, note });
            order.OnHold = false;
            await db.SaveChangesAsync(cancellationToken);
        }

        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok((await AdminOrders.ReadAsync(db, orderId, http.User, now, cancellationToken))!);
    }

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);

    private static ProblemHttpResult Missing() =>
        Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such order");
}
