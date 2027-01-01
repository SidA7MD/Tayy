using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Public;
using Thiyabi.Domain;
using CategoryRow = Thiyabi.Api.Infrastructure.Database.Entities.GarmentCategory;
using PriceVersionRow = Thiyabi.Api.Infrastructure.Database.Entities.PriceVersion;

namespace Thiyabi.Api.Modules.Catalog;

/// <summary>Contract: AdminCategory. Both prices are those in force, 0 until a price list names the garment.</summary>
public sealed record AdminCategory(
    Guid Id, string Code, Name Name, string Icon, bool IsActive, int CustomerPrice, int LaundryPrice);

/// <summary>Contract: CategoryInput.</summary>
public sealed record CategoryInput(string? Code, NameInput? Name, string? Icon, bool? IsActive);

/// <summary>Contract: PriceRow.</summary>
public sealed record PriceRow(Guid CategoryId, int CustomerPrice, int LaundryPrice);

/// <summary>Contract: PriceRow as it arrives.</summary>
public sealed record PriceRowInput(Guid? CategoryId, int? CustomerPrice, int? LaundryPrice);

/// <summary>Contract: PriceInput.</summary>
public sealed record PriceInput(DateTimeOffset? EffectiveFrom, string? Note, List<PriceRowInput>? Prices);

/// <summary>Contract: PriceVersion.</summary>
public sealed record PriceVersion(Guid Id, DateTime EffectiveFrom, string? Note, List<PriceRow> Prices);

/// <summary>
/// Garments and dated price lists: "Services et prix", for the owner. A list that exists is never edited, so an old
/// order can always be explained; a new price is a new list.
/// </summary>
public static partial class AdminCatalogEndpoints
{
    private const int HighestPrice = 100_000;

    public static RouteGroupBuilder MapAdminCatalog(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/categories", ListCategories).WithName("listAdminCategories").RequirePermission(Permissions.PricesManage);
        adminApi.MapPost("/categories", CreateCategory).WithName("createCategory").RequirePermission(Permissions.PricesManage);
        adminApi.MapPatch("/categories/{categoryId:guid}", UpdateCategory).WithName("updateCategory").RequirePermission(Permissions.PricesManage);
        adminApi.MapGet("/prices", ListPriceVersions).WithName("listPriceVersions").RequirePermission(Permissions.PricesManage);
        adminApi.MapPost("/prices", CreatePriceVersion).WithName("createPriceVersion").RequirePermission(Permissions.PricesManage);
        return adminApi;
    }

    private static async Task<Ok<List<AdminCategory>>> ListCategories(ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var prices = await PricesInForce(db, time.GetUtcNow(), cancellationToken);
        var rows = await db.GarmentCategories.AsNoTracking().OrderBy(c => c.Sort).ThenBy(c => c.Code).ToListAsync(cancellationToken);
        return TypedResults.Ok(rows.Select(row => ToContract(row, prices)).ToList());
    }

    private static async Task<Results<Created<AdminCategory>, ProblemHttpResult>> CreateCategory(
        CategoryInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (Check(body) is { } refusal)
        {
            return refusal;
        }

        var now = time.GetUtcNow();
        var row = new CategoryRow
        {
            Id = Guid.CreateVersion7(now),
            Sort = (await db.GarmentCategories.MaxAsync(c => (int?)c.Sort, cancellationToken) ?? 0) + 1,
            IsActive = body.IsActive ?? true,
        };
        Fill(row, body);
        db.GarmentCategories.Add(row);
        Audit.Add(db, http, now, "category.created", "garment_category", row.Id, null, Snapshot(row));
        return await SaveOrTaken(db, cancellationToken) is { } taken
            ? taken
            : TypedResults.Created($"/v1/admin/categories/{row.Id}", ToContract(row, []));
    }

    private static async Task<Results<Ok<AdminCategory>, ProblemHttpResult>> UpdateCategory(
        Guid categoryId, CategoryInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var row = await db.GarmentCategories.SingleOrDefaultAsync(c => c.Id == categoryId, cancellationToken);
        if (row is null)
        {
            return Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such garment");
        }

        if (Check(body) is { } refusal)
        {
            return refusal;
        }

        // Taken off the list while bags wait to be counted, the laundry could no longer count these pieces.
        if (row.IsActive && body.IsActive == false && await db.OrderItems.AnyAsync(
            i => i.CategoryId == categoryId && i.Order.CountedAt == null && i.Order.Status != OrderStatus.Cancelled, cancellationToken))
        {
            return Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.CategoryInUse, "Orders not counted yet hold this garment");
        }

        var now = time.GetUtcNow();
        var before = Snapshot(row);
        Fill(row, body);
        row.IsActive = body.IsActive ?? row.IsActive;
        Audit.Add(db, http, now, "category.changed", "garment_category", row.Id, before, Snapshot(row));
        return await SaveOrTaken(db, cancellationToken) is { } taken
            ? taken
            : TypedResults.Ok(ToContract(row, await PricesInForce(db, now, cancellationToken)));
    }

    /// <summary>Newest first, those still to come included.</summary>
    private static async Task<Ok<List<PriceVersion>>> ListPriceVersions(ThiyabiDb db, CancellationToken cancellationToken)
    {
        var rows = await db.PriceVersions.AsNoTracking().Include(v => v.Prices).ThenInclude(p => p.Category)
            .OrderByDescending(v => v.EffectiveFrom).ToListAsync(cancellationToken);
        return TypedResults.Ok(rows.Select(ToContract).ToList());
    }

    private static async Task<Results<Created<PriceVersion>, ProblemHttpResult>> CreatePriceVersion(
        PriceInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var active = await db.GarmentCategories.AsNoTracking().Where(c => c.IsActive).OrderBy(c => c.Sort).ToListAsync(cancellationToken);
        var errors = new Dictionary<string, string[]>();
        if (body.EffectiveFrom is null) errors["effectiveFrom"] = ["required"];
        if (body.Note?.Trim().Length > 200) errors["note"] = ["length:0-200"];
        var wrong =
            body.Prices is null || body.Prices.Any(p => p?.CategoryId is null || p.CustomerPrice is null || p.LaundryPrice is null) ? "required"
            : body.Prices.Any(p => p.CustomerPrice is < 0 or > HighestPrice || p.LaundryPrice is < 0 or > HighestPrice) ? $"between:0-{HighestPrice}"
            : body.Prices.Any(p => active.All(c => c.Id != p.CategoryId)) ? "unknown_category"
            : body.Prices.DistinctBy(p => p.CategoryId).Count() != body.Prices.Count ? "duplicate_category"
            : body.Prices.Count != active.Count ? "every_category" // a garment without a price could not be sold
            : null;
        if (wrong is not null) errors["prices"] = [wrong];
        if (errors.Count > 0)
        {
            return Wrong(errors);
        }

        // One minute of grace, for "from now on" sent by a computer whose clock is a little behind.
        var now = time.GetUtcNow();
        if (body.EffectiveFrom < now.AddMinutes(-1))
        {
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.DateInPast, "A price list cannot start in the past");
        }

        var row = new PriceVersionRow
        {
            Id = Guid.CreateVersion7(now),
            EffectiveFrom = body.EffectiveFrom!.Value.UtcDateTime,
            Note = string.IsNullOrWhiteSpace(body.Note) ? null : body.Note.Trim(),
            CreatedBy = Sessions.UserId(http.User),
            CreatedAt = now.UtcDateTime,
        };
        foreach (var category in active)
        {
            var price = body.Prices!.Single(p => p.CategoryId == category.Id);
            row.Prices.Add(new Infrastructure.Database.Entities.Price
            {
                PriceVersionId = row.Id,
                CategoryId = category.Id,
                CustomerPrice = price.CustomerPrice!.Value,
                LaundryPrice = price.LaundryPrice!.Value,
            });
        }

        var created = new PriceVersion(
            row.Id, row.EffectiveFrom, row.Note, [.. row.Prices.Select(p => new PriceRow(p.CategoryId, p.CustomerPrice, p.LaundryPrice))]);
        db.PriceVersions.Add(row);
        Audit.Add(db, http, now, "prices.published", "price_version", row.Id, null, created);
        return await SaveOrTaken(db, cancellationToken, "effectiveFrom") is { } taken
            ? taken
            : TypedResults.Created((string?)null, created);
    }

    private static async Task<Dictionary<Guid, PriceRow>> PricesInForce(ThiyabiDb db, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var version = await PriceList.VersionInForceAsync(db, now, cancellationToken);
        return await db.Prices.AsNoTracking().Where(p => p.PriceVersionId == version)
            .ToDictionaryAsync(p => p.CategoryId, p => new PriceRow(p.CategoryId, p.CustomerPrice, p.LaundryPrice), cancellationToken);
    }

    private static ProblemHttpResult? Check(CategoryInput body)
    {
        var errors = new Dictionary<string, string[]>();
        if (body.Code is null || !CodeFormat().IsMatch(body.Code)) errors["code"] = ["format"];
        if (body.Icon is null || !CodeFormat().IsMatch(body.Icon)) errors["icon"] = ["format"];
        if (body.Name?.Ar?.Trim().Length is not (>= 1 and <= 60) || body.Name.Fr?.Trim().Length is not (>= 1 and <= 60)) errors["name"] = ["length:1-60"];
        return errors.Count == 0 ? null : Wrong(errors);
    }

    private static void Fill(CategoryRow row, CategoryInput body)
    {
        row.Code = body.Code!;
        row.Icon = body.Icon!;
        row.NameAr = body.Name!.Ar!.Trim();
        row.NameFr = body.Name.Fr!.Trim();
    }

    private static async Task<ProblemHttpResult?> SaveOrTaken(ThiyabiDb db, CancellationToken cancellationToken, string field = "code")
    {
        try
        {
            await db.SaveChangesAsync(cancellationToken);
            return null;
        }
        catch (DbUpdateException e) when (e.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
        {
            return Wrong(new Dictionary<string, string[]> { [field] = ["taken"] });
        }
    }

    private static object Snapshot(CategoryRow row) => new { row.Code, row.NameAr, row.NameFr, row.Icon, row.IsActive };

    private static AdminCategory ToContract(CategoryRow row, Dictionary<Guid, PriceRow> prices)
    {
        var price = prices.GetValueOrDefault(row.Id);
        return new AdminCategory(
            row.Id, row.Code, new Name(row.NameAr, row.NameFr), row.Icon, row.IsActive, price?.CustomerPrice ?? 0, price?.LaundryPrice ?? 0);
    }

    private static PriceVersion ToContract(PriceVersionRow row) => new(
        row.Id, row.EffectiveFrom, row.Note,
        [.. row.Prices.OrderBy(p => p.Category.Sort).Select(p => new PriceRow(p.CategoryId, p.CustomerPrice, p.LaundryPrice))]);

    private static ProblemHttpResult Wrong(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);

    [GeneratedRegex("^[a-z][a-z0-9_]{1,39}$")]
    private static partial Regex CodeFormat();
}
