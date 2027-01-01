using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;

namespace Thiyabi.Api.Modules.Public;

/// <summary>Contract: Name. The apps pick the language; the API sends both.</summary>
public sealed record Name(string Ar, string Fr);

/// <summary>Contract: Zone.</summary>
public sealed record Zone(Guid Id, string Code, Name Name, bool IsOpen);

/// <summary>listZones: the districts, open or planned, before anyone signs in.</summary>
public static class ZoneEndpoints
{
    public static RouteGroupBuilder MapZones(this RouteGroupBuilder publicApi)
    {
        publicApi.MapGet("/zones", ListZones).WithName("listZones");
        return publicApi;
    }

    private static async Task<Ok<List<Zone>>> ListZones(ThiyabiDb db, HttpResponse response, CancellationToken cancellationToken)
    {
        var zones = await db.Zones.AsNoTracking()
            .OrderBy(zone => zone.Sort).ThenBy(zone => zone.Code)
            .Select(zone => new Zone(zone.Id, zone.Code, new Name(zone.NameAr, zone.NameFr), zone.IsOpen))
            .ToListAsync(cancellationToken);

        response.Headers.CacheControl = "public, max-age=60"; // Public: cached for 60 seconds
        return TypedResults.Ok(zones);
    }
}
