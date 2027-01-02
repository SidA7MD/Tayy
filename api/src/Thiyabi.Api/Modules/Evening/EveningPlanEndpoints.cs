using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Slots;

namespace Thiyabi.Api.Modules.Evening;

/// <summary>Contract: EveningPlanInput. What arrives, so a missing field is refused instead of read as zero.</summary>
public sealed record EveningPlanInput(
    string? BookFrom, string? BookUntil, string? CollectFrom, string? CollectUntil, string? ReadyBy, string? WarnAt, string? DeliverFrom,
    string? DeliverUntil, int? Places, int? MinutesPerVisit, List<int>? Weekdays, Guid? LaundryId, Guid? DriverId, bool? AutoSend);

/// <summary>
/// getEveningPlan and saveEveningPlan: the whole evening on one page, for the owner. Saving it makes the weekly windows:
/// one on each chosen day, back the day after, and no other.
/// </summary>
public static class EveningPlanEndpoints
{
    public static RouteGroupBuilder MapEveningPlan(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/evening-plan", GetPlan).WithName("getEveningPlan").RequirePermission(Permissions.SettingsManage);
        adminApi.MapPut("/evening-plan", SavePlan).WithName("saveEveningPlan").RequirePermission(Permissions.SettingsManage);
        return adminApi;
    }

    private static async Task<Ok<EveningPlan>> GetPlan(ThiyabiDb db, CancellationToken cancellationToken) =>
        TypedResults.Ok(await EveningPlan.LoadAsync(db, cancellationToken) ?? EveningPlan.Proposed);

    private static async Task<Results<Ok<EveningPlan>, ProblemHttpResult>> SavePlan(
        EveningPlanInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var errors = Check(body);
        if (body.LaundryId is { } laundryId && !await db.Laundries.AnyAsync(l => l.Id == laundryId && l.Status != "ended", cancellationToken))
        {
            errors["laundryId"] = ["unknown"];
        }

        if (body.DriverId is { } driverId && !await db.Drivers.AnyAsync(d => d.UserId == driverId && d.User.Status == "active", cancellationToken))
        {
            errors["driverId"] = ["unknown"];
        }

        if (errors.Count > 0)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
        }

        var now = time.GetUtcNow();
        var plan = new EveningPlan(
            Active: true, body.BookFrom!, body.BookUntil!, body.CollectFrom!, body.CollectUntil!, body.ReadyBy!, body.WarnAt!, body.DeliverFrom!,
            body.DeliverUntil!, body.Places!.Value, body.MinutesPerVisit!.Value, [.. body.Weekdays!.Order()], body.LaundryId, body.DriverId,
            body.AutoSend!.Value);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        await db.Database.ExecuteSqlRawAsync("lock table app_settings in share row exclusive mode", cancellationToken);
        var before = await EveningPlan.LoadAsync(db, cancellationToken);
        await SaveAsync(db, EveningPlan.Key, System.Text.Json.JsonSerializer.Serialize(plan, System.Text.Json.JsonSerializerOptions.Web), http, now, cancellationToken);
        await SaveAsync(db, "bookingDays", "1", http, now, cancellationToken); // the apps of before show one day
        await ApplyAsync(db, plan, now, cancellationToken);
        Audit.Add(db, http, now, "evening_plan.saved", "app_settings", null, before, plan);
        await db.SaveChangesAsync(cancellationToken);
        await SlotWindows.OpenAsync(db, DateOnly.FromDateTime(now.UtcDateTime), cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(plan);
    }

    private static async Task SaveAsync(
        ThiyabiDb db, string key, string value, HttpContext http, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var row = await db.AppSettings.SingleOrDefaultAsync(s => s.Key == key, cancellationToken);
        if (row is null)
        {
            row = new AppSetting { Key = key };
            db.AppSettings.Add(row);
        }

        row.Value = value;
        row.UpdatedBy = Sessions.UserId(http.User);
        row.UpdatedAt = now.UtcDateTime;
    }

    /// <summary>
    /// The weekly windows, and the coming ones made from them. One that nobody booked follows or goes; a booked one that is not in
    /// the plan keeps its orders, and takes no new booking.
    /// </summary>
    private static async Task ApplyAsync(ThiyabiDb db, EveningPlan plan, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var startsAt = EveningPlan.HourOf(plan.CollectFrom)!.Value;
        var weekly = await db.SlotTemplates.ToListAsync(cancellationToken);
        foreach (var day in plan.Weekdays.Where(d => !weekly.Any(t => t.Weekday == d && t.StartsAt == startsAt)))
        {
            var added = new SlotTemplate { Id = Guid.CreateVersion7(now), Weekday = day, StartsAt = startsAt };
            weekly.Add(added);
            db.SlotTemplates.Add(added);
        }

        foreach (var template in weekly)
        {
            template.IsActive = template.StartsAt == startsAt && plan.Weekdays.Contains(template.Weekday);
            if (template.IsActive)
            {
                template.EndsAt = EveningPlan.HourOf(plan.CollectUntil)!.Value;
                template.Capacity = plan.Places;
                template.CutoffMinutes = (int)(startsAt - EveningPlan.HourOf(plan.BookUntil)!.Value).TotalMinutes;
                template.ReturnDays = 1;
                template.ReturnBy = EveningPlan.HourOf(plan.DeliverUntil)!.Value;
                template.LaundryReadyBy = EveningPlan.HourOf(plan.ReadyBy)!.Value;
            }
        }

        var coming = await db.Slots.FromSqlInterpolated($"select * from slots where starts_at > {now.UtcDateTime} for update").ToListAsync(cancellationToken);
        var ids = coming.ConvertAll(s => s.Id);
        var everBooked = await db.Orders.Where(o => ids.Contains(o.SlotId)).Select(o => o.SlotId).Distinct().ToListAsync(cancellationToken);
        foreach (var slot in coming)
        {
            var template = weekly.SingleOrDefault(
                t => t.IsActive && t.Weekday == (int)slot.Day.DayOfWeek && t.StartsAt == TimeOnly.FromDateTime(slot.StartsAt));
            if (template is not null)
            {
                (slot.StartsAt, slot.EndsAt, slot.BookableUntil, slot.ReturnDueAt, slot.LaundryDueAt) = SlotWindows.HoursOf(template, slot.Day);
                slot.Capacity = Math.Max(plan.Places, slot.Reserved);
                if (slot.ClosedReason == ChangedReason)
                {
                    (slot.IsClosed, slot.ClosedReason) = (false, null);
                }
            }
            else if (everBooked.Contains(slot.Id) || slot.Reserved > 0)
            {
                (slot.IsClosed, slot.ClosedReason) = (true, slot.ClosedReason ?? ChangedReason);
            }
            else
            {
                db.Slots.Remove(slot);
            }
        }
    }

    private const string ChangedReason = "weekly_window_changed";

    /// <summary>The hours follow one another: a day where one comes before the last would make every order late.</summary>
    private static Dictionary<string, string[]> Check(EveningPlanInput body)
    {
        var errors = new Dictionary<string, string[]>();
        TimeOnly? Hour(string name, string? text, TimeOnly? notBefore, bool orEqual)
        {
            var hour = EveningPlan.HourOf(text);
            if (hour is null) errors[name] = ["hour"];
            else if (notBefore is { } before && (orEqual ? hour < before : hour <= before)) errors[name] = ["too_early"];
            return hour;
        }

        var bookFrom = Hour("bookFrom", body.BookFrom, null, false);
        var bookUntil = Hour("bookUntil", body.BookUntil, bookFrom, false);
        var collectFrom = Hour("collectFrom", body.CollectFrom, bookUntil, true);
        var collectUntil = Hour("collectUntil", body.CollectUntil, collectFrom, false);
        var deliverFrom = Hour("deliverFrom", body.DeliverFrom, collectFrom, true);
        Hour("deliverUntil", body.DeliverUntil, deliverFrom > collectUntil ? deliverFrom : collectUntil, false);
        var warnAt = Hour("warnAt", body.WarnAt, null, false);
        var readyBy = Hour("readyBy", body.ReadyBy, warnAt, false);
        if (readyBy > deliverFrom) errors["readyBy"] = ["before_delivery"];
        if (body.Places is not (>= 1 and <= 1000)) errors["places"] = ["between:1-1000"];
        if (body.MinutesPerVisit is not (>= 3 and <= 60)) errors["minutesPerVisit"] = ["between:3-60"];
        if (body.Weekdays is not { Count: > 0 } days || days.Any(d => d is < 0 or > 6) || days.Distinct().Count() != days.Count)
        {
            errors["weekdays"] = ["at_least_one"];
        }

        if (body.AutoSend is null) errors["autoSend"] = ["required"];
        return errors;
    }
}
