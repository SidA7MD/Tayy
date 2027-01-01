using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Finance;

namespace Thiyabi.Api.Modules.Drivers;

/// <summary>Contract: DriverMission.</summary>
public sealed record DriverMission(string OrderCode, string Type, DateTime At, int Cash);

/// <summary>Contract: DriverDay.</summary>
public sealed record DriverDay(DateOnly Day, int Cash, List<DriverMission> Missions);

/// <summary>Contract: DriverHistory.</summary>
public sealed record DriverHistory(string Month, int Missions, int Cash, List<DriverDay> Days);

/// <summary>getDriverHistory: what the driver has done, without the people he met.</summary>
public static class DriverHistoryEndpoints
{
    public static RouteGroupBuilder MapDriverHistory(this RouteGroupBuilder driverApi)
    {
        driverApi.MapGet("/history", GetDriverHistory).WithName("getDriverHistory");
        return driverApi;
    }

    /// <summary>A pickup is a mission once its bags are at the laundry, a delivery once the customer has them.</summary>
    private static async Task<Results<Ok<DriverHistory>, ProblemHttpResult>> GetDriverHistory(
        string? month, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (Month.Of(month, time.GetUtcNow()) is not { } period)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong",
                new Dictionary<string, string[]> { ["month"] = ["format:yyyy-MM"] });
        }

        var driverId = Sessions.UserId(user);
        var missions = await db.Database.SqlQuery<DriverMission>($"""
            select o.code as "OrderCode", case when s.type = 'delivery' then 'delivery' else 'pickup' end as "Type", s.finished_at as "At",
                   case when s.type = 'delivery'
                        then coalesce((select sum(p.amount) from payments p
                                       where p.order_id = o.id and p.method = 'cash' and p.collected_by = {driverId} and p.status in ('confirmed', 'refunded')), 0)
                        else 0 end::int as "Cash"
            from stops s
            join orders o on o.id = s.order_id
            where s.driver_id = {driverId} and s.type in ('laundry_dropoff', 'delivery') and s.status in ('done', 'handed_over')
              and s.finished_at >= {period.From} and s.finished_at < {period.Until}
            order by s.finished_at desc
            """).ToListAsync(cancellationToken);
        var days = missions.GroupBy(m => DateOnly.FromDateTime(m.At))
            .Select(day => new DriverDay(day.Key, day.Sum(m => m.Cash), [.. day])).ToList();
        return TypedResults.Ok(new DriverHistory(period.Name, missions.Count, missions.Sum(m => m.Cash), days));
    }
}
