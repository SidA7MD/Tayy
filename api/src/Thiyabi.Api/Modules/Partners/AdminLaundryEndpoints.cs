using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using NetTopologySuite.Geometries;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Customers;
using Thiyabi.Api.Modules.Public;
using Thiyabi.Api.Modules.SignIn;
using Row = Thiyabi.Api.Infrastructure.Database.Entities.Laundry;

namespace Thiyabi.Api.Modules.Partners;

/// <summary>Contract: AdminLaundry. Load is the pieces it has to wash now; owed is what the ledger says Thiyabi still has to pay.</summary>
public sealed record AdminLaundry(
    Guid Id, Name Name, string Phone, string AddressLine, MapPoint Location, int DailyCapacity, int Load, bool AcceptingJobs,
    DateOnly? ContractSignedOn, string? PayoutPhone, string Status, int Owed);

/// <summary>Contract: AdminLaundryInput. The whole form: a contract date or a payout phone that is not sent is removed.</summary>
public sealed record AdminLaundryInput(
    NameInput? Name, string? Phone, string? AddressLine, MapPointInput? Location, int? DailyCapacity, DateOnly? ContractSignedOn,
    string? PayoutPhone, string? Status);

/// <summary>listLaundries, createLaundry, getAdminLaundry and updateLaundry: "Laveries partenaires", for owner and dispatcher.</summary>
public static class AdminLaundryEndpoints
{
    internal sealed record Balance(Guid LaundryId, int Owed);

    public static RouteGroupBuilder MapAdminLaundries(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/laundries", ListLaundries).WithName("listLaundries").RequirePermission(Permissions.PartnersManage);
        adminApi.MapPost("/laundries", CreateLaundry).WithName("createLaundry").RequirePermission(Permissions.PartnersManage);
        adminApi.MapGet("/laundries/{laundryId:guid}", GetLaundry).WithName("getAdminLaundry").RequirePermission(Permissions.PartnersManage);
        adminApi.MapPatch("/laundries/{laundryId:guid}", UpdateLaundry).WithName("updateLaundry").RequirePermission(Permissions.PartnersManage);
        return adminApi;
    }

    /// <summary>Partners of today first, then by name.</summary>
    private static async Task<Ok<List<AdminLaundry>>> ListLaundries(ThiyabiDb db, CancellationToken cancellationToken)
    {
        var rows = await db.Laundries.AsNoTracking().OrderBy(l => l.Status == "ended").ThenBy(l => l.NameFr).ToListAsync(cancellationToken);
        var owed = await OwedAsync(db, cancellationToken);
        var loads = await LaundryLoads.AllAsync(db, cancellationToken);
        return TypedResults.Ok(rows.Select(row => ToContract(row, owed, loads.GetValueOrDefault(row.Id))).ToList());
    }

    private static async Task<Results<Ok<AdminLaundry>, ProblemHttpResult>> GetLaundry(
        Guid laundryId, ThiyabiDb db, CancellationToken cancellationToken) =>
        await db.Laundries.AsNoTracking().SingleOrDefaultAsync(l => l.Id == laundryId, cancellationToken) is { } row
            ? TypedResults.Ok(await ReadAsync(db, row, cancellationToken))
            : Missing();

    private static async Task<Results<Created<AdminLaundry>, ProblemHttpResult>> CreateLaundry(
        AdminLaundryInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (Check(body) is { } refusal)
        {
            return refusal;
        }

        var now = time.GetUtcNow();
        var row = new Row { Id = Guid.CreateVersion7(now), AcceptingJobs = true, Status = "active", CreatedAt = now.UtcDateTime };
        Fill(row, body);
        db.Laundries.Add(row);
        Audit.Add(db, http, now, "laundry.created", "laundry", row.Id, null, Snapshot(row));
        await db.SaveChangesAsync(cancellationToken);
        return TypedResults.Created($"/v1/admin/laundries/{row.Id}", ToContract(row, [], load: 0));
    }

    private static async Task<Results<Ok<AdminLaundry>, ProblemHttpResult>> UpdateLaundry(
        Guid laundryId, AdminLaundryInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (await db.Laundries.SingleOrDefaultAsync(l => l.Id == laundryId, cancellationToken) is not { } row)
        {
            return Missing();
        }

        if (Check(body) is { } refusal)
        {
            return refusal;
        }

        var before = Snapshot(row);
        var payoutPhone = row.PayoutPhone;
        Fill(row, body);

        // Where the money goes: the history says that it changed and who did it, never the number.
        var after = Snapshot(row, payoutPhoneChanged: payoutPhone != row.PayoutPhone);
        Audit.Add(db, http, time.GetUtcNow(), "laundry.changed", "laundry", row.Id, before, after);
        await db.SaveChangesAsync(cancellationToken);
        return TypedResults.Ok(await ReadAsync(db, row, cancellationToken));
    }

    private static ProblemHttpResult? Check(AdminLaundryInput body)
    {
        var errors = new Dictionary<string, string[]>();
        if (body.Name?.Ar?.Trim().Length is not (>= 1 and <= 60) || body.Name.Fr?.Trim().Length is not (>= 1 and <= 60)) errors["name"] = ["length:1-60"];
        if (body.Phone is null || !CodeEndpoints.Phone().IsMatch(body.Phone)) errors["phone"] = ["mauritanian_phone"];
        if (body.PayoutPhone is not null && !CodeEndpoints.Phone().IsMatch(body.PayoutPhone)) errors["payoutPhone"] = ["mauritanian_phone"];
        if (body.AddressLine?.Trim().Length is not (>= 1 and <= 200)) errors["addressLine"] = ["length:1-200"];
        if (body.Location is not { Lat: >= -90 and <= 90, Lng: >= -180 and <= 180 }) errors["location"] = ["invalid"];
        if (body.DailyCapacity is not (>= 1 and <= 10_000)) errors["dailyCapacity"] = ["between:1-10000"];
        if (body.Status is not (null or "active" or "paused" or "ended")) errors["status"] = ["one_of:active,paused,ended"];
        return errors.Count == 0
            ? null
            : Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
    }

    private static void Fill(Row row, AdminLaundryInput body)
    {
        row.NameAr = body.Name!.Ar!.Trim();
        row.NameFr = body.Name.Fr!.Trim();
        row.Phone = body.Phone!;
        row.AddressLine = body.AddressLine!.Trim();
        row.Location = new Point(body.Location!.Lng!.Value, body.Location.Lat!.Value) { SRID = 4326 }; // PostGIS wants longitude first
        row.DailyCapacityPieces = body.DailyCapacity!.Value;
        row.ContractSignedOn = body.ContractSignedOn;
        row.PayoutPhone = body.PayoutPhone;
        row.Status = body.Status ?? row.Status;
    }

    private static object Snapshot(Row row, bool payoutPhoneChanged = false) => new
    {
        name = new Name(row.NameAr, row.NameFr),
        dailyCapacity = row.DailyCapacityPieces,
        row.ContractSignedOn,
        row.Status,
        payoutPhoneChanged,
    };

    /// <summary>The balance of each laundry's account. A debt is a credit, so the sum is turned round.</summary>
    private static async Task<Dictionary<Guid, int>> OwedAsync(ThiyabiDb db, CancellationToken cancellationToken) =>
        (await db.Database.SqlQuery<Balance>($"""
            select a.owner_id as "LaundryId", (-sum(l.amount))::int as "Owed"
            from ledger_accounts a join ledger_lines l on l.account_id = a.id
            where a.code like 'payable:laundry:%' and a.owner_id is not null
            group by a.owner_id
            """).ToListAsync(cancellationToken)).ToDictionary(b => b.LaundryId, b => b.Owed);

    private static async Task<AdminLaundry> ReadAsync(ThiyabiDb db, Row row, CancellationToken cancellationToken) =>
        ToContract(row, await OwedAsync(db, cancellationToken), (await LaundryLoads.OneAsync(db, row.Id, cancellationToken)).Load);

    private static AdminLaundry ToContract(Row row, Dictionary<Guid, int> owed, int load) => new(
        row.Id, new Name(row.NameAr, row.NameFr), row.Phone, row.AddressLine, new MapPoint(row.Location.Y, row.Location.X),
        row.DailyCapacityPieces, load, row.AcceptingJobs, row.ContractSignedOn, row.PayoutPhone, row.Status,
        Math.Max(0, owed.GetValueOrDefault(row.Id)));

    private static ProblemHttpResult Missing() =>
        Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such laundry");
}
