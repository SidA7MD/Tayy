using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Domain;
using EventRow = Thiyabi.Api.Infrastructure.Database.Entities.OrderEvent;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>Who is acting: a kind from ActorKind, and the user.</summary>
public sealed record Actor(string Kind, Guid UserId);

/// <summary>
/// The only place that changes the state of an order. The rule comes from OrderFlow, and every change adds its line
/// to order_events, saved with it or not at all.
/// </summary>
public static class OrderMoves
{
    /// <summary>
    /// Reads an order and keeps everyone else from changing it until the caller's transaction ends, so two people
    /// who act at once are served one after the other, each on what the other left. Null when it does not exist.
    /// </summary>
    public static async Task<Order?> LockAsync(ThiyabiDb db, Guid orderId, CancellationToken cancellationToken)
    {
        if (db.Database.CurrentTransaction is null)
        {
            throw new InvalidOperationException("Lock an order inside a transaction: without one the lock ends at once.");
        }

        var found = await db.Orders.FromSqlInterpolated($"select * from orders where id = {orderId} for update").ToListAsync(cancellationToken);
        return found.SingleOrDefault();
    }

    /// <summary>
    /// Moves a locked order, or answers false and changes nothing: refuse with invalid_transition. The caller fills
    /// what the new state needs (a laundry, a count) and saves once.
    /// </summary>
    public static bool TryMove(ThiyabiDb db, Order order, string to, Actor actor, DateTimeOffset now, object? data = null)
    {
        var from = order.Status;
        if (!OrderFlow.Allows(from, to, actor.Kind, order.OnHold))
        {
            return false;
        }

        var at = now.UtcDateTime;
        order.Status = to;
        switch (to)
        {
            case OrderStatus.Dispatched when from != OrderStatus.PickupEnRoute: order.DispatchedAt = at; break;
            case OrderStatus.PickedUp: order.PickedUpAt = at; break;
            case OrderStatus.AtLaundry: order.AtLaundryAt = at; break;
            case OrderStatus.Washing: order.CountedAt = at; break;
            case OrderStatus.Ready when from != OrderStatus.OutForDelivery: order.ReadyAt = at; break;
            case OrderStatus.OutForDelivery: order.OutAt = at; break;
            case OrderStatus.Delivered: order.DeliveredAt = at; break;
            case OrderStatus.Cancelled:
                order.CancelledAt = at;
                order.CancelledBy = actor.UserId;
                break;
        }

        AddLine(db, order, from, actor, now, data);
        return true;
    }

    /// <summary>
    /// Puts a locked order in any state of the main path, for a correction by hand: OrderFlow is not asked. The times of the
    /// states it is now past are filled with now where nobody recorded them, and those it has not reached are cleared.
    /// The caller fills what the state needs and saves.
    /// </summary>
    public static void Force(ThiyabiDb db, Order order, string to, Actor actor, DateTimeOffset now, object data)
    {
        var from = order.Status;
        var at = now.UtcDateTime;
        DateTime? Time(string state, DateTime? known) => OrderStatus.IsAtLeast(to, state) ? known ?? at : null;
        order.Status = to;
        order.DispatchedAt = Time(OrderStatus.Dispatched, order.DispatchedAt);
        order.PickedUpAt = Time(OrderStatus.PickedUp, order.PickedUpAt);
        order.AtLaundryAt = Time(OrderStatus.AtLaundry, order.AtLaundryAt);
        order.CountedAt = Time(OrderStatus.Washing, order.CountedAt);
        order.ReadyAt = Time(OrderStatus.Ready, order.ReadyAt);
        order.OutAt = Time(OrderStatus.OutForDelivery, order.OutAt);
        order.DeliveredAt = Time(OrderStatus.Delivered, order.DeliveredAt);
        AddLine(db, order, from, actor, now, data);
    }

    /// <summary>Cancels a locked order from any open state, for a correction by hand, and saves.</summary>
    public static Task ForceCancelAsync(
        ThiyabiDb db, Order order, string reason, Actor actor, DateTimeOffset now, CancellationToken cancellationToken)
    {
        // The driver has already been: that place was used.
        var freesPlace = order.Status is OrderStatus.Placed or OrderStatus.Dispatched or OrderStatus.PickupEnRoute;
        var from = order.Status;
        order.Status = OrderStatus.Cancelled;
        order.CancelledAt = now.UtcDateTime;
        order.CancelledBy = actor.UserId;
        AddLine(db, order, from, actor, now, new { reason, corrected = true });
        return FinishCancelAsync(db, order, reason, freesPlace, cancellationToken);
    }

    /// <summary>
    /// Cancels a locked order and saves: the place in the window is free again, and no driver keeps a stop for it.
    /// False, with nothing changed, when it is too late for this person.
    /// </summary>
    public static async Task<bool> TryCancelAsync(
        ThiyabiDb db, Order order, string reason, string? note, Actor actor, DateTimeOffset now, CancellationToken cancellationToken)
    {
        if (!TryMove(db, order, OrderStatus.Cancelled, actor, now, new { reason, note }))
        {
            return false;
        }

        await FinishCancelAsync(db, order, reason, freesPlace: true, cancellationToken);
        return true;
    }

    private static async Task FinishCancelAsync(
        ThiyabiDb db, Order order, string reason, bool freesPlace, CancellationToken cancellationToken)
    {
        order.CancelReason = reason;
        await db.SaveChangesAsync(cancellationToken);
        if (freesPlace)
        {
            await db.Database.ExecuteSqlInterpolatedAsync(
                $"update slots set reserved = reserved - 1 where id = {order.SlotId} and reserved > 0", cancellationToken);
        }

        await db.Database.ExecuteSqlInterpolatedAsync(
            $"update stops set status = 'cancelled' where order_id = {order.Id} and status not in ('done', 'failed', 'cancelled')", cancellationToken);
    }

    /// <summary>Adds a new order with the first line of its history.</summary>
    public static void Place(ThiyabiDb db, Order order, Actor actor, DateTimeOffset now)
    {
        order.Status = OrderStatus.Placed;
        order.PlacedAt = now.UtcDateTime;
        db.Orders.Add(order);
        AddLine(db, order, from: null, actor, now, data: null);
    }

    /// <summary>A line of history for something other than the state.</summary>
    public static void AddNote(ThiyabiDb db, Order order, string type, Actor actor, DateTimeOffset now, object data) =>
        db.OrderEvents.Add(new EventRow
        {
            Id = Guid.CreateVersion7(now),
            OrderId = order.Id,
            Type = type,
            ActorId = actor.UserId,
            ActorKind = actor.Kind,
            Data = JsonSerializer.Serialize(data, JsonSerializerOptions.Web),
            CreatedAt = now.UtcDateTime,
        });

    private static void AddLine(ThiyabiDb db, Order order, string? from, Actor actor, DateTimeOffset now, object? data) =>
        db.OrderEvents.Add(new EventRow
        {
            Id = Guid.CreateVersion7(now),
            OrderId = order.Id,
            Type = order.Status,
            FromStatus = from,
            ToStatus = order.Status,
            ActorId = actor.UserId,
            ActorKind = actor.Kind,
            Data = data is null ? "{}" : JsonSerializer.Serialize(data, JsonSerializerOptions.Web),
            CreatedAt = now.UtcDateTime,
        });
}
