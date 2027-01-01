using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Public;
using Thiyabi.Api.Modules.SignIn;
using Zone = Thiyabi.Api.Modules.Public.Zone;

namespace Thiyabi.Api.Modules.Drivers;

/// <summary>Contract: AdminDriver.</summary>
public sealed record AdminDriver(
    Guid Id, string FullName, string Phone, string Vehicle, string? Plate, List<Zone> Zones, bool OnDuty, int CashOnHand, int CashLimit,
    string Status);

/// <summary>Contract: AdminDriverInput. The whole form; a cash limit or a status that is not sent stays as it is.</summary>
public sealed record AdminDriverInput(
    string? FullName, string? Phone, string? Vehicle, string? Plate, List<Guid>? ZoneIds, int? CashLimit, string? Status);

/// <summary>Contract: NewPin. Shown once.</summary>
public sealed record NewPin(Guid UserId, string TemporaryPin);

/// <summary>listDrivers, createDriver, updateDriver and resetPin: "Livreurs", for owner and dispatcher.</summary>
public static class AdminDriverEndpoints
{
    public static RouteGroupBuilder MapAdminDrivers(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/drivers", ListDrivers).WithName("listDrivers").RequirePermission(Permissions.PartnersManage);
        adminApi.MapPost("/drivers", CreateDriver).WithName("createDriver").RequirePermission(Permissions.PartnersManage);
        adminApi.MapPatch("/drivers/{driverId:guid}", UpdateDriver).WithName("updateDriver").RequirePermission(Permissions.PartnersManage);
        adminApi.MapPost("/users/{userId:guid}/reset-pin", ResetPin).WithName("resetPin").RequirePermission(Permissions.PartnersManage);
        return adminApi;
    }

    /// <summary>Those who work first, then by name.</summary>
    private static async Task<Ok<List<AdminDriver>>> ListDrivers(ThiyabiDb db, CancellationToken cancellationToken)
    {
        var rows = await db.Drivers.AsNoTracking().Include(d => d.User).Include(d => d.Zones)
            .Where(d => d.User.Status != "deleted")
            .OrderBy(d => d.User.Status == "blocked").ThenBy(d => d.User.FullName)
            .ToListAsync(cancellationToken);
        var held = await DriverCash.AllAsync(db, cancellationToken);
        return TypedResults.Ok(rows.Select(row => ToContract(row, held.GetValueOrDefault(row.UserId))).ToList());
    }

    private static async Task<Results<Created<NewPin>, ProblemHttpResult>> CreateDriver(
        AdminDriverInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var (zones, refusal) = await CheckAsync(db, body, cancellationToken);
        if (refusal is not null)
        {
            return refusal;
        }

        var now = time.GetUtcNow();
        var row = new Driver
        {
            UserId = Guid.CreateVersion7(now),
            CashLimit = 10_000, // docs/02-product.md, "Rules"
            User = new User { Kind = "driver", Locale = "ar", Status = "active", CreatedAt = now.UtcDateTime },
        };
        row.User.Id = row.UserId;
        Fill(row, body, zones, now);
        db.Drivers.Add(row);
        var pin = Pins.New();
        db.Credentials.Add(new Credential
        {
            UserId = row.UserId,
            SecretHash = Passwords.Hash(pin),
            MustChange = true,
            UpdatedAt = now.UtcDateTime,
        });
        Audit.Add(db, http, now, "driver.created", "driver", row.UserId, null, Snapshot(row));
        return await SaveAsync(db, cancellationToken) is { } taken
            ? taken
            : TypedResults.Created($"/v1/admin/drivers/{row.UserId}", new NewPin(row.UserId, pin));
    }

    private static async Task<Results<Ok<AdminDriver>, ProblemHttpResult>> UpdateDriver(
        Guid driverId, AdminDriverInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var row = await db.Drivers.Include(d => d.User).Include(d => d.Zones)
            .SingleOrDefaultAsync(d => d.UserId == driverId && d.User.Status != "deleted", cancellationToken);
        if (row is null)
        {
            return Missing();
        }

        var (zones, refusal) = await CheckAsync(db, body, cancellationToken);
        if (refusal is not null)
        {
            return refusal;
        }

        var now = time.GetUtcNow();
        var before = Snapshot(row);
        var phone = row.User.Phone;
        Fill(row, body, zones, now);
        Audit.Add(db, http, now, "driver.changed", "driver", driverId, before, Snapshot(row, phoneChanged: phone != row.User.Phone));
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        if (await SaveAsync(db, cancellationToken) is { } taken)
        {
            return taken;
        }

        if (row.User.Status == "blocked")
        {
            await Sessions.EndAllAsync(db, driverId, now, cancellationToken);
        }

        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(ToContract(row, await DriverCash.OfAsync(db, driverId, cancellationToken)));
    }

    /// <summary>For drivers and laundries: a new PIN, shown once, that must be changed at the next sign-in.</summary>
    private static async Task<Results<Ok<NewPin>, ProblemHttpResult>> ResetPin(
        Guid userId, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (!await db.Users.AnyAsync(u => u.Id == userId && (u.Kind == "driver" || u.Kind == "laundry") && u.Status != "deleted", cancellationToken))
        {
            return Missing();
        }

        var now = time.GetUtcNow();
        var pin = Pins.New();
        var hash = Passwords.Hash(pin);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            insert into credentials (user_id, secret_hash, must_change, updated_at) values ({userId}, {hash}, true, {now.UtcDateTime})
            on conflict (user_id) do update
              set secret_hash = excluded.secret_hash, must_change = true, failed_attempts = 0, locked_until = null, updated_at = excluded.updated_at
            """, cancellationToken);
        await Sessions.EndAllAsync(db, userId, now, cancellationToken);
        Audit.Add(db, http, now, "pin.reset", "user", userId, null, null);
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Ok(new NewPin(userId, pin));
    }

    private static async Task<(List<Infrastructure.Database.Entities.Zone> Zones, ProblemHttpResult? Refusal)> CheckAsync(
        ThiyabiDb db, AdminDriverInput body, CancellationToken cancellationToken)
    {
        var ids = body.ZoneIds?.Distinct().ToList() ?? [];
        var zones = await db.Zones.Where(z => ids.Contains(z.Id)).ToListAsync(cancellationToken);
        var errors = new Dictionary<string, string[]>();
        if (body.FullName?.Trim().Length is not (>= 1 and <= 120)) errors["fullName"] = ["length:1-120"];
        if (body.Phone is null || !CodeEndpoints.Phone().IsMatch(body.Phone)) errors["phone"] = ["mauritanian_phone"];
        if (body.Vehicle?.Trim().Length is not (>= 1 and <= 60)) errors["vehicle"] = ["length:1-60"];
        if (body.Plate?.Trim().Length > 20) errors["plate"] = ["length:0-20"];
        if (body.ZoneIds is null) errors["zoneIds"] = ["required"];
        else if (zones.Count != ids.Count) errors["zoneIds"] = ["unknown"];
        if (body.CashLimit is not (null or (>= 0 and <= 1_000_000))) errors["cashLimit"] = ["between:0-1000000"];
        if (body.Status is not (null or "active" or "blocked")) errors["status"] = ["one_of:active,blocked"];
        return (zones, errors.Count == 0 ? null : Invalid(errors));
    }

    private static void Fill(Driver row, AdminDriverInput body, List<Infrastructure.Database.Entities.Zone> zones, DateTimeOffset now)
    {
        row.User.FullName = body.FullName!.Trim();
        row.User.Phone = body.Phone;
        row.User.Status = body.Status ?? row.User.Status;
        row.User.UpdatedAt = now.UtcDateTime;
        row.Vehicle = body.Vehicle!.Trim();
        row.Plate = string.IsNullOrWhiteSpace(body.Plate) ? null : body.Plate.Trim();
        row.CashLimit = body.CashLimit ?? row.CashLimit;
        if (row.User.Status == "blocked")
        {
            row.OnDuty = false;
            row.DutySince = null;
        }

        row.Zones.Clear();
        foreach (var zone in zones)
        {
            row.Zones.Add(zone);
        }
    }

    /// <summary>Two drivers cannot share a phone: the database decides.</summary>
    private static async Task<ProblemHttpResult?> SaveAsync(ThiyabiDb db, CancellationToken cancellationToken)
    {
        try
        {
            await db.SaveChangesAsync(cancellationToken);
            return null;
        }
        catch (DbUpdateException e) when (e.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
        {
            return Invalid(new() { ["phone"] = ["taken"] });
        }
    }

    private static object Snapshot(Driver row, bool phoneChanged = false) => new
    {
        row.User.FullName,
        row.User.Status,
        row.Vehicle,
        row.Plate,
        row.CashLimit,
        zones = row.Zones.Select(z => z.Code).Order(StringComparer.Ordinal).ToList(),
        phoneChanged,
    };

    private static AdminDriver ToContract(Driver row, int held) => new(
        row.UserId, row.User.FullName, row.User.Phone!, row.Vehicle, row.Plate,
        [.. row.Zones.OrderBy(z => z.Sort).ThenBy(z => z.Code, StringComparer.Ordinal)
            .Select(z => new Zone(z.Id, z.Code, new Name(z.NameAr, z.NameFr), z.IsOpen))],
        row.OnDuty, held, row.CashLimit, row.User.Status);

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);

    private static ProblemHttpResult Missing() =>
        Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such driver or laundry");
}
