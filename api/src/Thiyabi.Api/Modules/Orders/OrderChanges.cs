using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Modules.Customers;
using Thiyabi.Api.Modules.Slots;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>Contract: OrderChange. What is not sent stays; a driver note of null is removed.</summary>
public sealed record OrderChange(Guid? SlotId, Guid? AddressId, JsonElement DriverNote, string? PaymentMethod);

public enum ChangeResult
{
    Changed,
    Locked,
    SlotFull,
    SlotClosed,
}

public static class OrderChanges
{
    /// <summary>
    /// Changes a locked order and saves. Moving to another window takes the new place before it gives the old one back,
    /// so a refusal changes nothing once the caller's transaction ends.
    /// </summary>
    public static async Task<(Dictionary<string, string[]>? Errors, ChangeResult Result)> ApplyAsync(
        ThiyabiDb db, Order order, OrderChange change, Actor actor, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var note = change.DriverNote.ValueKind == JsonValueKind.String ? change.DriverNote.GetString()!.Trim() : null;
        var address = change.AddressId is null
            ? null
            : await AddressEndpoints.Mine(db, order.CustomerId).AsNoTracking().Include(a => a.Zone)
                .SingleOrDefaultAsync(a => a.Id == change.AddressId, cancellationToken);
        var errors = new Dictionary<string, string[]>();
        if (change.AddressId is not null && address is null) errors["addressId"] = ["unknown"];
        if (address is { Zone.IsOpen: false }) errors["addressId"] = ["zone_closed"];
        if (change.PaymentMethod is not (null or "cash" or "bankily")) errors["paymentMethod"] = ["one_of:cash,bankily"];
        if (change.DriverNote.ValueKind is not (JsonValueKind.Undefined or JsonValueKind.Null or JsonValueKind.String) || note?.Length > 200)
        {
            errors["driverNote"] = ["length:0-200"];
        }

        if (errors.Count > 0)
        {
            return (errors, ChangeResult.Locked);
        }

        if (!OrderFlow.AllowsChange(order.Status, actor.Kind, order.OnHold))
        {
            return (null, ChangeResult.Locked);
        }

        var changed = new List<string>();
        var oldPickup = order.PickupFrom;
        if (change.SlotId is { } slotId && slotId != order.SlotId)
        {
            var place = await MoveAsync(db, order, slotId, now, cancellationToken);
            if (place != PlaceResult.Taken)
            {
                return (null, place == PlaceResult.Full ? ChangeResult.SlotFull : ChangeResult.SlotClosed);
            }

            changed.Add("slot");
        }

        if (address is not null)
        {
            OrderBooking.CopyAddress(order, address);
            order.DriverNote = address.DriverNote; // the note belongs to the door
            changed.Add("address");
        }

        if (change.DriverNote.ValueKind != JsonValueKind.Undefined)
        {
            order.DriverNote = string.IsNullOrEmpty(note) ? null : note;
            changed.Add("driver_note");
        }

        if (change.PaymentMethod is { } method && method != order.PaymentMethod)
        {
            order.PaymentMethod = method;
            changed.Add("payment_method");
        }

        if (changed.Count > 0)
        {
            // What changed, never the address itself.
            OrderMoves.AddNote(db, order, "changed", actor, now, new { changed, pickupBefore = oldPickup, pickupNow = order.PickupFrom });
            await db.SaveChangesAsync(cancellationToken);
            await LateAlerts.CatchUpAsync(db, order.Id, now, cancellationToken);
        }

        return (null, ChangeResult.Changed);
    }

    private static async Task<PlaceResult> MoveAsync(
        ThiyabiDb db, Order order, Guid slotId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        // Both windows, always in the same order: two orders that swap windows never wait for each other for ever.
        var oldSlotId = order.SlotId;
        await db.Database.ExecuteSqlInterpolatedAsync(
            $"select 1 from slots where id in ({oldSlotId}, {slotId}) order by id for update", cancellationToken);
        var place = await SlotWindows.TakePlaceAsync(db, slotId, now, cancellationToken);
        if (place != PlaceResult.Taken)
        {
            return place;
        }

        await db.Database.ExecuteSqlInterpolatedAsync(
            $"update slots set reserved = reserved - 1 where id = {oldSlotId} and reserved > 0", cancellationToken);
        var slot = await db.Slots.AsNoTracking().SingleAsync(s => s.Id == slotId, cancellationToken);
        OrderBooking.CopySlot(order, slot);

        // Already sent to a driver: the stops follow. On another day they go to the end of that day's round.
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            update stops s set
                window_from = case when s.type = 'pickup' then {slot.StartsAt} else s.window_from end,
                window_to = case when s.type = 'pickup' then {slot.EndsAt} else s.window_to end,
                position = case when s.day = {slot.Day} then s.position else
                    (select coalesce(max(x.position), 0) from stops x where x.driver_id = s.driver_id and x.day = {slot.Day})
                    + case when s.type = 'pickup' then 1 else 2 end end,
                day = {slot.Day}
            where s.order_id = {order.Id} and s.type in ('pickup', 'laundry_dropoff') and s.status = 'pending'
            """, cancellationToken);
        return PlaceResult.Taken;
    }
}
