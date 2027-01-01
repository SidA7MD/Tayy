using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Modules.Public;

namespace Thiyabi.Api.Modules.Catalog;

/// <summary>A kind of garment with both prices. For the API only: the customer must never receive LaundryPrice.</summary>
public sealed record PricedCategory(Guid Id, string Code, Name Name, string Icon, int CustomerPrice, int LaundryPrice);

/// <summary>The price list in force, with the kinds still on offer. An order copies these prices when it is placed.</summary>
public sealed record PriceList(Guid? VersionId, IReadOnlyList<PricedCategory> Categories)
{
    private const int MostPieces = 500; // of one kind, as order_items allows

    /// <summary>The list as customers see it, without what the laundry receives.</summary>
    public List<Category> ForCustomers() => [.. Categories.Select(c => new Category(c.Id, c.Code, c.Name, c.Icon, c.CustomerPrice))];

    /// <summary>What is wrong with a list of pieces, as a field code, or null.</summary>
    public string? Check(List<ItemInput>? items) =>
        items is null || items.Any(i => i?.CategoryId is null || i.Quantity is null) ? "required"
        : items.Any(i => i.Quantity is < 0 or > MostPieces) ? $"quantity:0-{MostPieces}"
        : items.Any(i => Categories.All(c => c.Id != i.CategoryId)) ? "unknown_category"
        : items.DistinctBy(i => i.CategoryId).Count() != items.Count ? "duplicate_category"
        : null;

    /// <summary>The checked pieces with their prices, without the kinds nobody chose.</summary>
    public List<(PricedCategory Category, int Quantity)> Choose(List<ItemInput> items) =>
        [.. items.Where(i => i.Quantity > 0).Select(i => (Categories.Single(c => c.Id == i.CategoryId), i.Quantity!.Value))];

    /// <summary>The latest list that has started. One dated later waits for its day.</summary>
    public static async Task<PriceList> InForceAsync(ThiyabiDb db, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var versionId = await VersionInForceAsync(db, now, cancellationToken);
        var categories = await db.Prices.AsNoTracking()
            .Where(p => p.PriceVersionId == versionId && p.Category.IsActive)
            .OrderBy(p => p.Category.Sort).ThenBy(p => p.Category.Code)
            .Select(p => new PricedCategory(p.CategoryId, p.Category.Code, new Name(p.Category.NameAr, p.Category.NameFr),
                p.Category.Icon, p.CustomerPrice, p.LaundryPrice))
            .ToListAsync(cancellationToken);
        return new PriceList(versionId, categories);
    }

    /// <summary>Null before the first list starts.</summary>
    public static Task<Guid?> VersionInForceAsync(ThiyabiDb db, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var at = now.UtcDateTime;
        return db.PriceVersions
            .Where(v => v.EffectiveFrom <= at)
            .OrderByDescending(v => v.EffectiveFrom)
            .Select(v => (Guid?)v.Id)
            .FirstOrDefaultAsync(cancellationToken);
    }
}
