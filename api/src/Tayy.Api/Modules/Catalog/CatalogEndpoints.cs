using Microsoft.AspNetCore.Http.HttpResults;
using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Infrastructure.Errors;
using Tayy.Api.Modules.Public;
using Tayy.Api.Modules.Settings;
using Tayy.Domain;

namespace Tayy.Api.Modules.Catalog;

/// <summary>Contract: Category. Price is what the customer pays, margin included.</summary>
public sealed record Category(Guid Id, string Code, Name Name, string Icon, int Price);

/// <summary>Contract: ItemInput.</summary>
public sealed record ItemInput(Guid? CategoryId, int? Quantity);

/// <summary>Contract: QuoteInput.</summary>
public sealed record QuoteInput(List<ItemInput>? Items);

/// <summary>Contract: PriceLine.</summary>
public sealed record PriceLine(Name Category, int Quantity, int UnitPrice, int Amount);

/// <summary>Contract: Price. Kind is estimate until the laundry has counted, then final.</summary>
public sealed record Price(
    string Kind, List<PriceLine> Lines, int Pieces, int ItemsTotal, int DeliveryFee, int Discount, int Adjustment, int Total);

/// <summary>listCategories, before sign-in, and quote, the live estimate of step 1 of booking.</summary>
public static class CatalogEndpoints
{
    private const int MostPieces = 1000;

    public static RouteGroupBuilder MapCategories(this RouteGroupBuilder publicApi)
    {
        publicApi.MapGet("/categories", ListCategories).WithName("listCategories");
        return publicApi;
    }

    public static RouteGroupBuilder MapQuotes(this RouteGroupBuilder customerApi)
    {
        customerApi.MapPost("/quotes", Quote).WithName("quote");
        return customerApi;
    }

    private static async Task<Ok<List<Category>>> ListCategories(
        TayyDb db, TimeProvider time, HttpResponse response, CancellationToken cancellationToken)
    {
        var list = await PriceList.InForceAsync(db, time.GetUtcNow(), cancellationToken);
        response.Headers.CacheControl = "public, max-age=60"; // Public: cached for 60 seconds
        return TypedResults.Ok(list.Categories.Select(c => new Category(c.Id, c.Code, c.Name, c.Icon, c.CustomerPrice)).ToList());
    }

    private static async Task<Results<Ok<Price>, ProblemHttpResult>> Quote(
        QuoteInput body, TayyDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var list = await PriceList.InForceAsync(db, time.GetUtcNow(), cancellationToken);
        var known = list.Categories.ToDictionary(c => c.Id);
        string? wrong =
            body.Items is null || body.Items.Any(i => i?.CategoryId is null || i.Quantity is null) ? "required"
            : body.Items.Any(i => i.Quantity is < 0 or > MostPieces) ? $"quantity:0-{MostPieces}"
            : body.Items.Any(i => !known.ContainsKey(i.CategoryId!.Value)) ? "unknown_category"
            : body.Items.DistinctBy(i => i.CategoryId).Count() != body.Items.Count ? "duplicate_category"
            : null;
        if (wrong is not null)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong",
                new Dictionary<string, string[]> { ["items"] = [wrong] });
        }

        var chosen = body.Items!.Where(i => i.Quantity > 0).Select(i => (Category: known[i.CategoryId!.Value], Quantity: i.Quantity!.Value)).ToList();
        var settings = await SettingValues.LoadAsync(db, cancellationToken);
        var price = PriceCalculator.Calculate(
            [.. chosen.Select(c => new PricedPieces(c.Quantity, c.Category.CustomerPrice, c.Category.LaundryPrice))],
            new DeliveryTerms(settings.Read("deliveryFee", 0), settings.Read<int?>("freeDeliveryFrom", null)));

        // Neither the laundry's amount nor the margin leaves here.
        return TypedResults.Ok(new Price(
            "estimate",
            [.. chosen.Select(c => new PriceLine(
                c.Category.Name, c.Quantity, c.Category.CustomerPrice, PriceCalculator.Amount(c.Quantity, c.Category.CustomerPrice)))],
            price.Pieces, price.ItemsTotal, price.DeliveryFee, price.Discount, price.Adjustment, price.Total));
    }
}
