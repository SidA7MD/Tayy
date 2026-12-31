using Microsoft.EntityFrameworkCore;
using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Modules.Public;

namespace Tayy.Api.Modules.Catalog;

/// <summary>A kind of garment with both prices. For the API only: the customer must never receive LaundryPrice.</summary>
public sealed record PricedCategory(Guid Id, string Code, Name Name, string Icon, int CustomerPrice, int LaundryPrice);

/// <summary>The price list in force, with the kinds still on offer. An order copies these prices when it is placed.</summary>
public sealed record PriceList(Guid? VersionId, IReadOnlyList<PricedCategory> Categories)
{
    /// <summary>The latest list that has started. One dated later waits for its day.</summary>
    public static async Task<PriceList> InForceAsync(TayyDb db, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var at = now.UtcDateTime;
        var versionId = await db.PriceVersions
            .Where(v => v.EffectiveFrom <= at)
            .OrderByDescending(v => v.EffectiveFrom)
            .Select(v => (Guid?)v.Id)
            .FirstOrDefaultAsync(cancellationToken);
        var categories = await db.Prices.AsNoTracking()
            .Where(p => p.PriceVersionId == versionId && p.Category.IsActive)
            .OrderBy(p => p.Category.Sort).ThenBy(p => p.Category.Code)
            .Select(p => new PricedCategory(p.CategoryId, p.Category.Code, new Name(p.Category.NameAr, p.Category.NameFr),
                p.Category.Icon, p.CustomerPrice, p.LaundryPrice))
            .ToListAsync(cancellationToken);
        return new PriceList(versionId, categories);
    }
}
