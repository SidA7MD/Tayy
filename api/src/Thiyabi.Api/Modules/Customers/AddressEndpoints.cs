using System.Linq.Expressions;
using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using NetTopologySuite.Geometries;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Public;
using Row = Thiyabi.Api.Infrastructure.Database.Entities.Address;

namespace Thiyabi.Api.Modules.Customers;

/// <summary>Contract: Point, in degrees.</summary>
public sealed record MapPoint(double Lat, double Lng);

/// <summary>Contract: Point as it arrives, so a missing number is refused instead of read as zero.</summary>
public sealed record MapPointInput(double? Lat, double? Lng);

/// <summary>Contract: Address.</summary>
public sealed record Address(
    Guid Id, string Kind, string Label, Zone Zone, string Line, string? DriverNote, MapPoint Location, bool IsDefault);

/// <summary>Contract: AddressInput.</summary>
public sealed record AddressInput(
    string? Kind, string? Label, Guid? ZoneId, string? Line, string? DriverNote, MapPointInput? Location, bool? IsDefault);

/// <summary>
/// listAddresses, createAddress, updateAddress and deleteAddress. Under /v1/customer, which only a customer token opens.
/// A customer with addresses always has exactly one default. Orders keep their own copy, so a change here never moves one.
/// </summary>
public static class AddressEndpoints
{
    internal static readonly Expression<Func<Row, Address>> ToContract = a => new Address(
        a.Id, a.Kind, a.Label, new Zone(a.Zone.Id, a.Zone.Code, new Name(a.Zone.NameAr, a.Zone.NameFr), a.Zone.IsOpen),
        a.Line, a.DriverNote, ToPoint(a.Location), a.IsDefault);

    public static RouteGroupBuilder MapAddresses(this RouteGroupBuilder customerApi)
    {
        customerApi.MapGet("/addresses", ListAddresses).WithName("listAddresses");
        customerApi.MapPost("/addresses", CreateAddress).WithName("createAddress");
        customerApi.MapPatch("/addresses/{addressId:guid}", UpdateAddress).WithName("updateAddress");
        customerApi.MapDelete("/addresses/{addressId:guid}", DeleteAddress).WithName("deleteAddress");
        return customerApi;
    }

    private static async Task<Ok<List<Address>>> ListAddresses(ClaimsPrincipal user, ThiyabiDb db, CancellationToken cancellationToken)
    {
        var addresses = await Mine(db, Sessions.UserId(user)).AsNoTracking()
            .OrderByDescending(a => a.IsDefault).ThenBy(a => a.CreatedAt).ThenBy(a => a.Id)
            .Select(ToContract)
            .ToListAsync(cancellationToken);
        return TypedResults.Ok(addresses);
    }

    private static async Task<Results<Created<Address>, ProblemHttpResult>> CreateAddress(
        AddressInput body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (await Check(body, db, cancellationToken) is { } refusal)
        {
            return refusal;
        }

        var customerId = Sessions.UserId(user);
        var now = time.GetUtcNow();
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        if (!await LockCustomer(db, customerId, cancellationToken))
        {
            return NotActive();
        }

        var row = new Row { Id = Guid.CreateVersion7(now), CustomerId = customerId, CreatedAt = now.UtcDateTime };
        Fill(row, body);
        row.IsDefault = body.IsDefault == true || !await Mine(db, customerId).AnyAsync(cancellationToken);
        if (row.IsDefault)
        {
            await ClearDefault(db, customerId, cancellationToken);
        }

        db.Addresses.Add(row);
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return TypedResults.Created($"/v1/customer/addresses/{row.Id}", await Read(db, row.Id, cancellationToken));
    }

    private static async Task<Results<Ok<Address>, ProblemHttpResult>> UpdateAddress(
        Guid addressId, AddressInput body, ClaimsPrincipal user, ThiyabiDb db, CancellationToken cancellationToken)
    {
        var customerId = Sessions.UserId(user);
        if (!await Mine(db, customerId).AnyAsync(a => a.Id == addressId, cancellationToken))
        {
            return Missing();
        }

        if (await Check(body, db, cancellationToken) is { } refusal)
        {
            return refusal;
        }

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        if (!await LockCustomer(db, customerId, cancellationToken))
        {
            return NotActive();
        }

        // Read again under the lock: another phone may have removed it or changed the default.
        var row = await Mine(db, customerId).SingleOrDefaultAsync(a => a.Id == addressId, cancellationToken);
        if (row is null)
        {
            return Missing();
        }

        Fill(row, body);
        if (body.IsDefault == true && !row.IsDefault)
        {
            await ClearDefault(db, customerId, cancellationToken);
            row.IsDefault = true;
        }

        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return TypedResults.Ok(await Read(db, row.Id, cancellationToken));
    }

    private static async Task<Results<NoContent, ProblemHttpResult>> DeleteAddress(
        Guid addressId, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var customerId = Sessions.UserId(user);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        if (!await LockCustomer(db, customerId, cancellationToken))
        {
            return NotActive();
        }

        var row = await Mine(db, customerId).SingleOrDefaultAsync(a => a.Id == addressId, cancellationToken);
        if (row is null)
        {
            return Missing();
        }

        // An order holds a copy, not a link: the address is in use while an open order still says the same.
        var inUse = await db.Orders.AnyAsync(
            o => o.CustomerId == customerId && o.Status != "delivered" && o.Status != "cancelled"
                && o.ZoneId == row.ZoneId && o.AddressLabel == row.Label && o.AddressLine == row.Line,
            cancellationToken);
        if (inUse)
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.AddressInUse, "An open order uses this address");
        }

        var wasDefault = row.IsDefault;
        row.IsDefault = false;
        row.DeletedAt = time.GetUtcNow().UtcDateTime;
        await db.SaveChangesAsync(cancellationToken);

        if (wasDefault)
        {
            var next = await Mine(db, customerId).OrderByDescending(a => a.CreatedAt).ThenByDescending(a => a.Id)
                .FirstOrDefaultAsync(cancellationToken);
            if (next is not null)
            {
                next.IsDefault = true;
                await db.SaveChangesAsync(cancellationToken);
            }
        }

        await transaction.CommitAsync(cancellationToken);
        return TypedResults.NoContent();
    }

    internal static IQueryable<Row> Mine(ThiyabiDb db, Guid customerId) =>
        db.Addresses.Where(a => a.CustomerId == customerId && a.DeletedAt == null);

    private static Task<Address> Read(ThiyabiDb db, Guid addressId, CancellationToken cancellationToken) =>
        db.Addresses.AsNoTracking().Where(a => a.Id == addressId).Select(ToContract).SingleAsync(cancellationToken);

    /// <summary>
    /// Changes to one customer's addresses and bookings wait for each other, inside the caller's transaction: two phones never
    /// leave two defaults, or a fourth open order. False when the account is not active.
    /// </summary>
    internal static async Task<bool> LockCustomer(ThiyabiDb db, Guid customerId, CancellationToken cancellationToken)
    {
        var found = await db.Database.SqlQuery<Guid>($"""
            select id as "Value" from users
            where id = {customerId} and kind = 'customer' and status = 'active' for update
            """).ToListAsync(cancellationToken);
        return found.Count == 1;
    }

    private static Task ClearDefault(ThiyabiDb db, Guid customerId, CancellationToken cancellationToken) =>
        Mine(db, customerId).Where(a => a.IsDefault)
            .ExecuteUpdateAsync(set => set.SetProperty(a => a.IsDefault, false), cancellationToken);

    /// <summary>The fields first, then the pin: it must fall inside the chosen district, and that district must be open.</summary>
    private static async Task<ProblemHttpResult?> Check(AddressInput body, ThiyabiDb db, CancellationToken cancellationToken)
    {
        var errors = await ErrorsOf(body, db, cancellationToken);
        if (errors.Count > 0)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
        }

        return await db.Zones.AnyAsync(z => z.Id == body.ZoneId && z.IsOpen, cancellationToken) && await IsInside(body, db, cancellationToken)
            ? null
            : Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.LocationOutsideZone, "The pin is outside an open district");
    }

    internal static async Task<Dictionary<string, string[]>> ErrorsOf(AddressInput body, ThiyabiDb db, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        if (body.Kind is not ("home" or "work" or "other")) errors["kind"] = ["one_of:home,work,other"];
        if (body.Label?.Trim().Length is not (>= 1 and <= 60)) errors["label"] = ["length:1-60"];
        if (body.Line?.Trim().Length is not (>= 1 and <= 200)) errors["line"] = ["length:1-200"];
        if (body.DriverNote?.Trim().Length > 200) errors["driverNote"] = ["length:0-200"];
        if (body.Location is not { Lat: >= -90 and <= 90, Lng: >= -180 and <= 180 }) errors["location"] = ["invalid"];
        if (body.ZoneId is null || !await db.Zones.AnyAsync(z => z.Id == body.ZoneId, cancellationToken)) errors["zoneId"] = ["unknown"];
        return errors;
    }

    /// <summary>A district without an outline serves nobody yet: the database answers "not inside".</summary>
    internal static Task<bool> IsInside(AddressInput body, ThiyabiDb db, CancellationToken cancellationToken)
    {
        var pin = PinOf(body);
        return db.Zones.AnyAsync(z => z.Id == body.ZoneId && z.Area != null && z.Area.Covers(pin), cancellationToken);
    }

    internal static void Fill(Row row, AddressInput body)
    {
        row.Kind = body.Kind!;
        row.Label = body.Label!.Trim();
        row.ZoneId = body.ZoneId!.Value;
        row.Line = body.Line!.Trim();
        row.DriverNote = string.IsNullOrWhiteSpace(body.DriverNote) ? null : body.DriverNote.Trim();
        row.Location = PinOf(body);
    }

    // Read here, not in SQL: PostGIS has no ST_X or ST_Y for a geography.
    private static MapPoint ToPoint(Point location) => new(location.Y, location.X);

    // PostGIS wants longitude first.
    private static Point PinOf(AddressInput body) => new(body.Location!.Lng!.Value, body.Location.Lat!.Value) { SRID = 4326 };

    private static ProblemHttpResult Missing() =>
        Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such address");

    private static ProblemHttpResult NotActive() =>
        Problems.Refuse(StatusCodes.Status401Unauthorized, ErrorCodes.Unauthenticated, "Account not active");
}
