using System.Text.Json;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using NetTopologySuite.Geometries;
using Npgsql;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Row = Thiyabi.Api.Infrastructure.Database.Entities.Zone;

namespace Thiyabi.Api.Modules.Public;

/// <summary>Contract: Name as it arrives.</summary>
public sealed record NameInput(string? Ar, string? Fr);

/// <summary>Contract: ZoneInput. Area is a GeoJSON MultiPolygon; without one, a change keeps the outline it has.</summary>
public sealed record ZoneInput(string? Code, NameInput? Name, bool? IsOpen, JsonElement? Area);

/// <summary>listAdminZones, createZone and updateZone: the "Livreurs et zones" section, for owner and dispatcher.</summary>
public static partial class AdminZoneEndpoints
{
    private static readonly GeometryFactory Earth = new(new PrecisionModel(), 4326);

    public static RouteGroupBuilder MapAdminZones(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/zones", ListAdminZones).WithName("listAdminZones").RequirePermission(Permissions.PartnersManage);
        adminApi.MapPost("/zones", CreateZone).WithName("createZone").RequirePermission(Permissions.PartnersManage);
        adminApi.MapPatch("/zones/{zoneId:guid}", UpdateZone).WithName("updateZone").RequirePermission(Permissions.PartnersManage);
        return adminApi;
    }

    private static async Task<Ok<List<Zone>>> ListAdminZones(ThiyabiDb db, CancellationToken cancellationToken)
    {
        var zones = await db.Zones.AsNoTracking()
            .OrderBy(zone => zone.Sort).ThenBy(zone => zone.Code)
            .Select(zone => new Zone(zone.Id, zone.Code, new Name(zone.NameAr, zone.NameFr), zone.IsOpen))
            .ToListAsync(cancellationToken);
        return TypedResults.Ok(zones);
    }

    private static async Task<Results<Created<Zone>, ProblemHttpResult>> CreateZone(
        ZoneInput body, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var row = new Row
        {
            Id = Guid.CreateVersion7(time.GetUtcNow()),
            Sort = (await db.Zones.MaxAsync(zone => (int?)zone.Sort, cancellationToken) ?? 0) + 1,
        };
        db.Zones.Add(row);
        return await Save(row, body, db, cancellationToken) is { } refusal
            ? refusal
            : TypedResults.Created($"/v1/admin/zones/{row.Id}", ToContract(row));
    }

    private static async Task<Results<Ok<Zone>, ProblemHttpResult>> UpdateZone(
        Guid zoneId, ZoneInput body, ThiyabiDb db, CancellationToken cancellationToken)
    {
        var row = await db.Zones.SingleOrDefaultAsync(zone => zone.Id == zoneId, cancellationToken);
        if (row is null)
        {
            return Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such district");
        }

        return await Save(row, body, db, cancellationToken) is { } refusal ? refusal : TypedResults.Ok(ToContract(row));
    }

    private static async Task<ProblemHttpResult?> Save(Row row, ZoneInput body, ThiyabiDb db, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        var nameAr = body.Name?.Ar?.Trim();
        var nameFr = body.Name?.Fr?.Trim();
        if (body.Code is null || !CodeFormat().IsMatch(body.Code)) errors["code"] = ["format"];
        if (nameAr?.Length is not (>= 1 and <= 60) || nameFr?.Length is not (>= 1 and <= 60)) errors["name"] = ["length:1-60"];
        if (body.IsOpen is null) errors["isOpen"] = ["required"];

        var area = row.Area;
        if (body.Area is { ValueKind: not (JsonValueKind.Null or JsonValueKind.Undefined) } sent)
        {
            area = OutlineOf(sent);
            if (area is null) errors["area"] = ["invalid"];
        }
        else if (body.IsOpen == true && area is null)
        {
            // Open without an outline, it would refuse every pin.
            errors["area"] = ["required_to_open"];
        }

        if (errors.Count > 0)
        {
            return Wrong(errors);
        }

        row.Code = body.Code!;
        row.NameAr = nameAr!;
        row.NameFr = nameFr!;
        row.IsOpen = body.IsOpen!.Value;
        row.Area = area;
        try
        {
            await db.SaveChangesAsync(cancellationToken);
            return null;
        }
        catch (DbUpdateException e) when (e.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
        {
            return Wrong(new Dictionary<string, string[]> { ["code"] = ["taken"] });
        }
    }

    /// <summary>A GeoJSON MultiPolygon as PostGIS stores it, or null when it is not one: open rings, crossed lines, places off the map.</summary>
    private static MultiPolygon? OutlineOf(JsonElement area)
    {
        if (area.ValueKind != JsonValueKind.Object
            || !area.TryGetProperty("type", out var type) || type.ValueKind != JsonValueKind.String || !type.ValueEquals("MultiPolygon")
            || !area.TryGetProperty("coordinates", out var coordinates))
        {
            return null;
        }

        try
        {
            var polygons = Items(coordinates).Select(polygon =>
            {
                var rings = Items(polygon).Select(ring => Earth.CreateLinearRing(Items(ring).Select(PositionOf).ToArray())).ToArray();
                return Earth.CreatePolygon(rings[0], rings[1..]);
            }).ToArray();
            var outline = Earth.CreateMultiPolygon(polygons);
            return outline.IsValid ? outline : null;
        }
        catch (Exception e) when (e is FormatException or ArgumentException)
        {
            return null; // not the right shape, or a ring that does not close
        }
    }

    private static List<JsonElement> Items(JsonElement array) =>
        array.ValueKind == JsonValueKind.Array && array.GetArrayLength() > 0
            ? [.. array.EnumerateArray()]
            : throw new FormatException("A list with something in it was expected.");

    // GeoJSON and PostGIS agree: longitude first.
    private static Coordinate PositionOf(JsonElement position)
    {
        var numbers = Items(position);
        return numbers.Count >= 2
            && numbers[0].ValueKind == JsonValueKind.Number && numbers[1].ValueKind == JsonValueKind.Number
            && numbers[0].GetDouble() is >= -180 and <= 180 and var lng
            && numbers[1].GetDouble() is >= -90 and <= 90 and var lat
                ? new Coordinate(lng, lat)
                : throw new FormatException("A longitude and a latitude were expected.");
    }

    private static Zone ToContract(Row row) => new(row.Id, row.Code, new Name(row.NameAr, row.NameFr), row.IsOpen);

    private static ProblemHttpResult Wrong(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);

    [GeneratedRegex("^[a-z][a-z0-9_]{1,39}$")]
    private static partial Regex CodeFormat();
}
