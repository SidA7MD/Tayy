using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;

namespace Thiyabi.Api.Modules.Drivers;

/// <summary>Contract: DriverMe.</summary>
public sealed record DriverMe(Guid Id, string FullName, string Phone, string Vehicle, bool OnDuty, int CashLimit);

/// <summary>Contract: Duty.</summary>
public sealed record Duty(bool? OnDuty);

/// <summary>getDriver and setDuty: the head of "جولة اليوم".</summary>
public static class DriverEndpoints
{
    public static RouteGroupBuilder MapDriverAccount(this RouteGroupBuilder driverApi)
    {
        driverApi.MapGet("/me", GetDriver).WithName("getDriver");
        driverApi.MapPut("/duty", SetDuty).WithName("setDuty");
        return driverApi;
    }

    private static async Task<Ok<DriverMe>> GetDriver(ClaimsPrincipal user, ThiyabiDb db, CancellationToken cancellationToken) =>
        TypedResults.Ok(await ReadAsync(db, Sessions.UserId(user), cancellationToken));

    /// <summary>Saying the same thing twice keeps the hour the duty started.</summary>
    private static async Task<Results<Ok<DriverMe>, ProblemHttpResult>> SetDuty(
        Duty body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (body.OnDuty is not { } onDuty)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong",
                new Dictionary<string, string[]> { ["onDuty"] = ["required"] });
        }

        var id = Sessions.UserId(user);
        var since = onDuty ? time.GetUtcNow().UtcDateTime : (DateTime?)null;
        await db.Database.ExecuteSqlInterpolatedAsync(
            $"update drivers set on_duty = {onDuty}, duty_since = {since} where user_id = {id} and on_duty <> {onDuty}", cancellationToken);
        return TypedResults.Ok(await ReadAsync(db, id, cancellationToken));
    }

    private static Task<DriverMe> ReadAsync(ThiyabiDb db, Guid id, CancellationToken cancellationToken) =>
        db.Drivers.AsNoTracking().Where(d => d.UserId == id)
            .Select(d => new DriverMe(d.UserId, d.User.FullName, d.User.Phone!, d.Vehicle, d.OnDuty, d.CashLimit))
            .SingleAsync(cancellationToken);
}
