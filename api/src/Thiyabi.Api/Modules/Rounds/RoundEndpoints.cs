using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;

namespace Thiyabi.Api.Modules.Rounds;

/// <summary>getRound and getStop: what the driver's phone loads, and keeps for when there is no network.</summary>
public static class RoundEndpoints
{
    public static RouteGroupBuilder MapRound(this RouteGroupBuilder driverApi)
    {
        driverApi.MapGet("/round", GetRound).WithName("getRound");
        driverApi.MapGet("/stops/{stopId:guid}", GetStop).WithName("getStop");
        return driverApi;
    }

    private static async Task<Ok<Round>> GetRound(
        DateOnly? day, ClaimsPrincipal user, HttpRequest request, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var now = time.GetUtcNow();
        return TypedResults.Ok(await Rounds.ReadAsync(
            db, Sessions.UserId(user), day ?? RoundPlanner.Today(now), Rounds.LanguageOf(request), now, cancellationToken));
    }

    private static async Task<Results<Ok<StopDetails>, ProblemHttpResult>> GetStop(
        Guid stopId, ClaimsPrincipal user, HttpRequest request, ThiyabiDb db, CancellationToken cancellationToken)
    {
        var stop = await db.Stops.AsNoTracking().Where(s => s.Id == stopId).Select(s => new { s.DriverId }).SingleOrDefaultAsync(cancellationToken);
        if (stop is null)
        {
            return Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such stop");
        }

        return stop.DriverId == Sessions.UserId(user)
            ? TypedResults.Ok(await Rounds.StopAsync(db, stopId, Rounds.LanguageOf(request), cancellationToken))
            : Problems.Refuse(StatusCodes.Status403Forbidden, ErrorCodes.NotYourStop, "Another driver has this stop");
    }
}
