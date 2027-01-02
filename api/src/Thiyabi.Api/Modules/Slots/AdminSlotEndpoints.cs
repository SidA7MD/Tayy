using System.Globalization;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Domain;
using Template = Thiyabi.Api.Infrastructure.Database.Entities.SlotTemplate;

namespace Thiyabi.Api.Modules.Slots;

/// <summary>Contract: SlotTemplate. Hours are "16:00"; weekday 0 is Sunday.</summary>
public sealed record WeeklyWindow(
    Guid? Id, int? Weekday, string? From, string? To, int? Capacity, int? CutoffMinutes, int? ReturnDays, string? ReturnBy,
    string? LaundryReadyBy, bool? IsActive);

/// <summary>Contract: SlotClosure.</summary>
public sealed record SlotClosure(DateTimeOffset? From, DateTimeOffset? To, string? Reason);

/// <summary>
/// listSlotTemplates, saveSlotTemplate and closeSlots: the windows of "Contrôle de l’application", for the owner.
/// listAdminSlots: the windows to book, for whoever takes orders by phone.
/// </summary>
public static class AdminSlotEndpoints
{
    private const int LongestClosureDays = 60;

    public static RouteGroupBuilder MapAdminSlots(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/slots", ListSlots).WithName("listAdminSlots").RequirePermission(Permissions.OrdersCreate);
        adminApi.MapGet("/slot-templates", ListTemplates).WithName("listSlotTemplates").RequirePermission(Permissions.PricesManage);
        adminApi.MapPut("/slot-templates/{templateId:guid}", SaveTemplate).WithName("saveSlotTemplate").RequirePermission(Permissions.PricesManage);
        adminApi.MapPost("/slot-closures", CloseSlots).WithName("closeSlots").RequirePermission(Permissions.PricesManage);
        return adminApi;
    }

    /// <summary>All that are open for booking, also the days that customers do not see yet.</summary>
    private static async Task<Ok<List<SlotDay>>> ListSlots(ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken) =>
        TypedResults.Ok(await SlotEndpoints.ReadAsync(db, SlotWindows.DaysAhead + 1, time.GetUtcNow(), cancellationToken));

    private static async Task<Ok<List<WeeklyWindow>>> ListTemplates(ThiyabiDb db, CancellationToken cancellationToken)
    {
        var templates = await db.SlotTemplates.AsNoTracking().OrderBy(t => t.Weekday).ThenBy(t => t.StartsAt).ToListAsync(cancellationToken);
        return TypedResults.Ok(templates.Select(ToContract).ToList());
    }

    /// <summary>
    /// Changes the weekly window and the coming windows made from it. One that nobody booked follows entirely; a booked
    /// one keeps its hours, because they were promised, and takes no new booking if the weekly window moved or stopped.
    /// </summary>
    private static async Task<Results<Ok<WeeklyWindow>, ProblemHttpResult>> SaveTemplate(
        Guid templateId, WeeklyWindow body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        var from = HourOf(body.From);
        var to = HourOf(body.To);
        var returnBy = HourOf(body.ReturnBy);
        var laundryReadyBy = HourOf(body.LaundryReadyBy);
        if (body.Weekday is not (>= 0 and <= 6)) errors["weekday"] = ["between:0-6"];
        if (from is null) errors["from"] = ["hour"];
        if (to is null || to <= from) errors["to"] = ["after_from"];
        if (body.Capacity is not (>= 0 and <= 1000)) errors["capacity"] = ["between:0-1000"];
        if (body.CutoffMinutes is not (>= 0 and <= 1440)) errors["cutoffMinutes"] = ["between:0-1440"];
        if (body.ReturnDays is not (>= 0 and <= 7)) errors["returnDays"] = ["between:0-7"];
        if (returnBy is null || (body.ReturnDays == 0 && returnBy <= to)) errors["returnBy"] = ["after_pickup"];
        if (laundryReadyBy is null || laundryReadyBy > returnBy) errors["laundryReadyBy"] = ["before_return"];
        else if (body.ReturnDays == 0 && laundryReadyBy <= to) errors["laundryReadyBy"] = ["after_pickup"]; // late from the first minute
        if (body.IsActive is null) errors["isActive"] = ["required"];
        if (errors.Count > 0)
        {
            return Wrong(errors);
        }

        var now = time.GetUtcNow();
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var template = await db.SlotTemplates.SingleOrDefaultAsync(t => t.Id == templateId, cancellationToken);
        if (template is null)
        {
            return Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such weekly window");
        }

        // The coming windows of this template, locked: nobody books one while it changes.
        var oldStart = template.StartsAt;
        var oldEnd = template.EndsAt;
        var oldWeekday = template.Weekday;
        var coming = (await db.Slots.FromSqlInterpolated($"select * from slots where starts_at > {now.UtcDateTime} for update").ToListAsync(cancellationToken))
            .Where(s => (int)s.Day.DayOfWeek == oldWeekday && TimeOnly.FromDateTime(s.StartsAt) == oldStart)
            .ToList();
        if (coming.Any(s => s.Reserved > body.Capacity))
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.CapacityBelowReserved, "More places are booked already");
        }

        var before = ToContract(template);
        template.Weekday = body.Weekday!.Value;
        template.StartsAt = from!.Value;
        template.EndsAt = to!.Value;
        template.Capacity = body.Capacity!.Value;
        template.CutoffMinutes = body.CutoffMinutes!.Value;
        template.ReturnDays = body.ReturnDays!.Value;
        template.ReturnBy = returnBy!.Value;
        template.LaundryReadyBy = laundryReadyBy!.Value;
        template.IsActive = body.IsActive!.Value;

        var ids = coming.Select(s => s.Id).ToList();
        var everBooked = await db.Orders.Where(o => ids.Contains(o.SlotId)).Select(o => o.SlotId).Distinct().ToListAsync(cancellationToken);
        var moved = template.Weekday != oldWeekday || template.StartsAt != oldStart || template.EndsAt != oldEnd;
        foreach (var slot in coming)
        {
            if (everBooked.Contains(slot.Id) || slot.Reserved > 0)
            {
                slot.Capacity = template.Capacity;
                if ((!template.IsActive || moved) && !slot.IsClosed)
                {
                    slot.IsClosed = true; // the bookings stay, no new one comes
                    slot.ClosedReason = "weekly_window_changed";
                }
            }
            else if (!template.IsActive || template.Weekday != oldWeekday)
            {
                db.Slots.Remove(slot);
            }
            else
            {
                var hours = SlotWindows.HoursOf(template, slot.Day);
                (slot.StartsAt, slot.EndsAt, slot.BookableUntil, slot.ReturnDueAt, slot.LaundryDueAt) = hours;
                slot.Capacity = template.Capacity;
            }
        }

        Audit.Add(db, http, now, "slot_template.saved", "slot_template", template.Id, before, ToContract(template));
        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException e) when (e.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
        {
            return Wrong(new Dictionary<string, string[]> { ["from"] = ["taken"] });
        }

        await SlotWindows.OpenAsync(db, DateOnly.FromDateTime(now.UtcDateTime), cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(ToContract(template));
    }

    /// <summary>Closes every window that starts in the period, and answers with the bookings in them: those customers need a call.</summary>
    private static async Task<Results<Created<List<AdminOrderRow>>, ProblemHttpResult>> CloseSlots(
        SlotClosure body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var now = time.GetUtcNow();
        var reason = body.Reason?.Trim();
        var errors = new Dictionary<string, string[]>();
        if (body.From is null) errors["from"] = ["required"];
        if (body.To is null || body.To <= body.From || body.To <= now) errors["to"] = ["after_from"];
        else if (body.To > now.AddDays(LongestClosureDays)) errors["to"] = [$"within_days:{LongestClosureDays}"];
        if (reason?.Length is not (>= 1 and <= 200)) errors["reason"] = ["length:1-200"];
        if (errors.Count > 0)
        {
            return Wrong(errors);
        }

        var start = body.From!.Value.UtcDateTime;
        var end = body.To!.Value.UtcDateTime;
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        await SlotWindows.OpenAsync(db, DateOnly.FromDateTime(now.UtcDateTime), DateOnly.FromDateTime(end), cancellationToken);
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            update slots set is_closed = true, closed_reason = {reason} where starts_at >= {start} and starts_at < {end}
            """, cancellationToken);
        Audit.Add(db, http, now, "slots.closed", "slot", null, null, new { from = start, to = end, reason });
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        var touched = db.Orders.AsNoTracking()
            .Where(o => o.PickupFrom >= start && o.PickupFrom < end && (o.Status == OrderStatus.Placed || o.Status == OrderStatus.Dispatched))
            .OrderBy(o => o.PickupFrom).ThenBy(o => o.Number);
        return TypedResults.Created((string?)null, await AdminOrders.Rows(touched, now).ToListAsync(cancellationToken));
    }

    private static TimeOnly? HourOf(string? text) =>
        TimeOnly.TryParseExact(text, "HH:mm", CultureInfo.InvariantCulture, DateTimeStyles.None, out var hour) ? hour : null;

    private static WeeklyWindow ToContract(Template t) => new(
        t.Id, t.Weekday, Hour(t.StartsAt), Hour(t.EndsAt), t.Capacity, t.CutoffMinutes, t.ReturnDays, Hour(t.ReturnBy),
        Hour(t.LaundryReadyBy), t.IsActive);

    private static string Hour(TimeOnly time) => time.ToString("HH:mm", CultureInfo.InvariantCulture);

    private static ProblemHttpResult Wrong(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
}
