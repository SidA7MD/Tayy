using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Api.Modules.Settings;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Evening;

/// <summary>Contract: EveningCount.</summary>
public sealed record EveningCount(int Total, int Done);

/// <summary>Contract: EveningLaundry. What the driver leaves there tonight, what he takes, and what is not ready yet.</summary>
public sealed record EveningLaundry(Guid Id, string Name, string Phone, int ToLeave, int BagsToLeave, int Ready, int Due, List<string> NotReady);

/// <summary>Contract: EveningDriver. LastVisit is when the last customer should be served; TooLong when that is after the end.</summary>
public sealed record EveningDriver(Guid Id, string Name, bool OnDuty, int Left, DateTime? LastVisit, bool TooLong);

/// <summary>Contract: Evening.</summary>
public sealed record Evening(
    DateOnly Day, bool Planned, BookingState Booking, bool ClosedByHand, int Booked, int Places, int ToSend, EveningCount ToCollect, EveningCount ToDeliver,
    DateTime? ReadyBy, DateTime? WarnAt, List<EveningLaundry> Laundries, List<EveningDriver> Drivers);

/// <summary>Contract: EveningSend.</summary>
public sealed record EveningSend(Guid? LaundryId, Guid? DriverId, bool? AcceptOverCapacity);

/// <summary>Contract: EveningBooking.</summary>
public sealed record EveningBooking(bool? Open);

/// <summary>getEvening, sendEvening and setEveningBooking: tonight on one page, and the two things to decide there.</summary>
public static class EveningEndpoints
{
    private const string ByHand = "closed_by_hand";

    public static RouteGroupBuilder MapEvening(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/evening", GetEvening).WithName("getEvening").RequirePermission(Permissions.OrdersDispatch);
        adminApi.MapPost("/evening/send", Send).WithName("sendEvening").RequirePermission(Permissions.OrdersDispatch).WithIdempotency();
        adminApi.MapPut("/evening/booking", SetBooking).WithName("setEveningBooking").RequirePermission(Permissions.OrdersDispatch);
        return adminApi;
    }

    private static async Task<Ok<Evening>> GetEvening(ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken) =>
        TypedResults.Ok(await ReadAsync(db, time.GetUtcNow(), cancellationToken));

    private static async Task<Ok<EveningSent>> Send(
        EveningSend body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken) =>
        TypedResults.Ok(await EveningSender.SendAsync(
            db, await EveningPlan.LoadAsync(db, cancellationToken), body.LaundryId, body.DriverId, body.AcceptOverCapacity == true,
            new Actor(ActorKind.Admin, Sessions.UserId(user)), false, time.GetUtcNow(), cancellationToken));

    /// <summary>A breakdown, or already enough work: no new booking tonight, or again. The orders that are booked stay.</summary>
    private static async Task<Results<Ok<Evening>, ProblemHttpResult>> SetBooking(
        EveningBooking body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (body.Open is not { } open)
        {
            return Problems.Refuse(
                StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", new Dictionary<string, string[]> { ["open"] = ["required"] });
        }

        var now = time.GetUtcNow();
        var (at, today) = (now.UtcDateTime, RoundPlanner.Today(now));
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var changed = await db.Slots.Where(s => s.Day == today && s.BookableUntil > at && s.IsClosed == open)
            .ExecuteUpdateAsync(set => set.SetProperty(s => s.IsClosed, !open).SetProperty(s => s.ClosedReason, open ? null : ByHand), cancellationToken);
        if (changed > 0)
        {
            Audit.Add(db, http, now, open ? "evening.opened" : "evening.closed", "slot", null, null, new { day = today });
            await db.SaveChangesAsync(cancellationToken);
        }

        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(await ReadAsync(db, now, cancellationToken));
    }

    private static async Task<Evening> ReadAsync(ThiyabiDb db, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var settings = await SettingValues.LoadAsync(db, cancellationToken);
        var plan = EveningPlan.Read(settings);
        var today = RoundPlanner.Today(now);
        var start = today.ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc);
        var end = start.AddDays(1);

        // What is collected today, and what goes back today: the clothes of yesterday and whatever is late.
        var orders = await db.Orders.AsNoTracking()
            .Where(o => o.Status != OrderStatus.Cancelled
                && ((o.PickupFrom >= start && o.PickupFrom < end) || (o.ReturnDueAt >= start && o.ReturnDueAt < end)
                    || (o.ReturnDueAt < start && o.Status != OrderStatus.Delivered && o.PickedUpAt != null)))
            .OrderBy(o => o.Number)
            .Select(o => new
            {
                Code = o.Code!,
                o.Status,
                o.LaundryId,
                o.PickedUpAt,
                Bags = o.OrderBags.Count == 0 ? o.DeclaredBags : o.OrderBags.Count,
                Collected = o.PickupFrom >= start && o.PickupFrom < end,
            })
            .ToListAsync(cancellationToken);
        var collect = orders.Where(o => o.Collected).ToList();
        var deliver = orders.Where(o => !o.Collected && o.PickedUpAt != null).ToList();
        var laundries = await db.Laundries.AsNoTracking().Where(l => l.Status != "ended").OrderBy(l => l.NameFr)
            .Select(l => new { l.Id, l.NameFr, l.Phone }).ToListAsync(cancellationToken);
        var slots = await db.Slots.AsNoTracking().Where(s => s.Day == today)
            .Select(s => new { s.Capacity, s.Reserved, Shut = s.IsClosed && s.BookableUntil > now.UtcDateTime }).ToListAsync(cancellationToken);

        var drivers = new List<EveningDriver>();
        foreach (var driver in await db.Drivers.AsNoTracking()
            .Where(d => d.Stops.Any(s => s.Day <= today && (s.Status == "pending" || s.Status == "en_route" || s.Status == "arrived")))
            .OrderBy(d => d.User.FullName).Select(d => new { d.UserId, d.User.FullName, d.OnDuty }).ToListAsync(cancellationToken))
        {
            var round = await Rounds.Rounds.ReadAsync(db, driver.UserId, today, "fr", now, cancellationToken);
            var last = round.Stops.Where(s => s.Type == StopType.Delivery || s.Type == StopType.Pickup).Max(s => s.ExpectedAt);
            drivers.Add(new EveningDriver(
                driver.UserId, driver.FullName, driver.OnDuty, round.Remaining, last,
                plan is not null && last > EveningPlan.On(today, plan.DeliverUntil).AddMinutes(-plan.MinutesPerVisit)));
        }

        return new Evening(
            today, plan is not null, (await Bookings.ReadAsync(db, settings, now, cancellationToken)).Booking, slots.Any(s => s.Shut),
            slots.Sum(s => s.Reserved), slots.Sum(s => s.Capacity), collect.Count(o => o.Status == OrderStatus.Placed),
            new EveningCount(collect.Count, collect.Count(o => o.PickedUpAt != null)),
            new EveningCount(deliver.Count, deliver.Count(o => o.Status == OrderStatus.Delivered)),
            plan is null ? null : EveningPlan.On(today, plan.ReadyBy), plan is null ? null : EveningPlan.On(today, plan.WarnAt),
            [
                .. laundries.Select(l =>
                {
                    var leave = collect.Where(
                        o => o.LaundryId == l.Id && o.Status is (OrderStatus.Dispatched or OrderStatus.PickupEnRoute or OrderStatus.PickedUp)).ToList();
                    var due = deliver.Where(o => o.LaundryId == l.Id).ToList();
                    var late = due.Where(o => o.Status is OrderStatus.PickedUp or OrderStatus.AtLaundry or OrderStatus.Washing).ToList();
                    return new EveningLaundry(
                        l.Id, l.NameFr, l.Phone, leave.Count, leave.Sum(o => o.Bags), due.Count - late.Count, due.Count, [.. late.Select(o => o.Code)]);
                }).Where(l => l.ToLeave + l.Due > 0),
            ],
            drivers);
    }
}
