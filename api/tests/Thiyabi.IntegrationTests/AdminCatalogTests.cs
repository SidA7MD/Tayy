using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;

namespace Thiyabi.IntegrationTests;

public sealed class AdminCatalogTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Categories = "/v1/admin/categories";
    private const string Prices = "/v1/admin/prices";
    private static readonly Guid Boubou = Guid.Parse("01970000-0000-7000-8000-000000000201");
    private static readonly Guid Melhfa = Guid.Parse("01970000-0000-7000-8000-000000000202");
    private static readonly Guid Other = Guid.Parse("01970000-0000-7000-8000-000000000203");

    [Fact]
    public async Task The_owner_sees_both_prices()
    {
        var list = await (await fixture.AdminAsync("owner")).GetAsync(Categories).Json();

        var boubou = Assert.Single(list.EnumerateArray(), c => c.GetProperty("code").GetString() == "boubou");
        Assert.Equal(52, boubou.GetProperty("customerPrice").GetInt32());
        Assert.Equal(50, boubou.GetProperty("laundryPrice").GetInt32());
    }

    [Fact]
    public async Task A_new_garment_is_sold_once_a_price_list_names_it()
    {
        var owner = await fixture.AdminAsync("owner");
        var created = await owner.PostAsJsonAsync(Categories, Garment("tapis")).Json(HttpStatusCode.Created);
        var id = created.GetProperty("id").GetGuid();
        Assert.Equal(0, created.GetProperty("customerPrice").GetInt32());
        Assert.DoesNotContain("tapis", await fixture.Api.CreateClient().GetStringAsync("/v1/public/categories"), StringComparison.Ordinal);

        // Every garment on offer needs its price in the new list.
        await owner.PostAsJsonAsync(Prices, List(DateTimeOffset.UtcNow)).Problem(HttpStatusCode.BadRequest, "validation_failed");
        var published = await owner.PostAsJsonAsync(Prices, List(DateTimeOffset.UtcNow, (id, 200, 180))).Json(HttpStatusCode.Created);

        Assert.Equal(4, published.GetProperty("prices").GetArrayLength());
        Assert.Contains("tapis", await fixture.Api.CreateClient().GetStringAsync("/v1/public/categories"), StringComparison.Ordinal);
        await using var db = fixture.NewDb();
        var versionId = published.GetProperty("id").GetGuid();
        var line = await db.AuditLogs.AsNoTracking().SingleAsync(a => a.EntityId == versionId);
        Assert.Equal("prices.published", line.Action);

        await db.PriceVersions.Where(v => v.Id == versionId).ExecuteDeleteAsync();
        await db.GarmentCategories.Where(c => c.Id == id).ExecuteDeleteAsync();
    }

    [Fact]
    public async Task Price_lists_are_newest_first_and_never_start_in_the_past()
    {
        var owner = await fixture.AdminAsync("owner");
        var tomorrow = DateTimeOffset.UtcNow.AddDays(1);

        await owner.PostAsJsonAsync(Prices, List(DateTimeOffset.UtcNow.AddHours(-1))).Problem(HttpStatusCode.UnprocessableEntity, "date_in_past");
        var next = await owner.PostAsJsonAsync(Prices, List(tomorrow)).Json(HttpStatusCode.Created);
        await owner.PostAsJsonAsync(Prices, List(tomorrow)).Problem(HttpStatusCode.BadRequest, "validation_failed");
        var all = await owner.GetAsync(Prices).Json();

        Assert.Equal(next.GetProperty("id").GetGuid(), all[0].GetProperty("id").GetGuid());
        Assert.Equal(2, all.GetArrayLength());
        await using var db = fixture.NewDb();
        await db.PriceVersions.Where(v => v.Id == next.GetProperty("id").GetGuid()).ExecuteDeleteAsync();
    }

    [Fact]
    public async Task Wrong_prices_are_refused()
    {
        var owner = await fixture.AdminAsync("owner");

        await AssertPrices(owner, null, "required");
        await AssertPrices(owner, [Row(Boubou, -1, 0), Row(Melhfa, 22, 20), Row(Other, 32, 30)], "between:0-100000");
        await AssertPrices(owner, [Row(Boubou, 52, 50), Row(Melhfa, 22, 20), Row(Guid.NewGuid(), 32, 30)], "unknown_category");
        await AssertPrices(owner, [Row(Boubou, 52, 50), Row(Boubou, 22, 20), Row(Other, 32, 30)], "duplicate_category");
        await AssertPrices(owner, [Row(Boubou, 52, 50)], "every_category");
    }

    [Fact]
    public async Task A_garment_is_renamed_but_not_removed_while_bags_wait_to_be_counted()
    {
        var owner = await fixture.AdminAsync("owner");
        var renamed = await owner.PatchAsJsonAsync($"{Categories}/{Melhfa}", new { code = "melhfa", name = new { ar = "ملحفة", fr = "Melhafa" }, icon = "melhfa" }).Json();
        Assert.Equal("Melhafa", renamed.GetProperty("name").GetProperty("fr").GetString());
        Assert.True(renamed.GetProperty("isActive").GetBoolean());
        Assert.Equal(22, renamed.GetProperty("customerPrice").GetInt32());

        // TY-2477 and TY-2482 wait with boubous inside.
        await owner.PatchAsJsonAsync($"{Categories}/{Boubou}", new { code = "boubou", name = new { ar = "دراعة", fr = "Boubou" }, icon = "boubou", isActive = false })
            .Problem(HttpStatusCode.Conflict, "category_in_use");
    }

    [Fact]
    public async Task Wrong_fields_a_taken_code_and_an_unknown_garment_are_refused()
    {
        var owner = await fixture.AdminAsync("owner");

        var problem = await owner.PostAsJsonAsync(Categories, new { code = "Tapis rouge" }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["code", "icon", "name"], problem.Fields());
        await owner.PostAsJsonAsync(Categories, Garment("boubou")).Problem(HttpStatusCode.BadRequest, "validation_failed");
        await owner.PatchAsJsonAsync($"{Categories}/{Guid.NewGuid()}", Garment("rideau")).Problem(HttpStatusCode.NotFound, "not_found");
    }

    [Fact]
    public async Task Only_the_owner_sees_and_changes_prices()
    {
        var dispatcher = await fixture.AdminAsync("dispatcher");

        await dispatcher.GetAsync(Categories).Problem(HttpStatusCode.Forbidden, "forbidden");
        await dispatcher.PostAsJsonAsync(Prices, new { }).Problem(HttpStatusCode.Forbidden, "forbidden");
        await fixture.Api.CreateClient().GetAsync(Prices).Problem(HttpStatusCode.Unauthorized, "unauthenticated");
    }

    private static object Garment(string code) => new { code, name = new { ar = "سجاد", fr = "Tapis" }, icon = "shirt" };

    private static object Row(Guid categoryId, int customerPrice, int laundryPrice) => new { categoryId, customerPrice, laundryPrice };

    private static object List(DateTimeOffset effectiveFrom, params (Guid Id, int Customer, int Laundry)[] more) => new
    {
        effectiveFrom,
        note = "Test",
        prices = new[] { Row(Boubou, 52, 50), Row(Melhfa, 22, 20), Row(Other, 32, 30) }.Concat(more.Select(m => Row(m.Id, m.Customer, m.Laundry))),
    };

    private static async Task AssertPrices(HttpClient owner, object[]? prices, string reason)
    {
        var problem = await owner.PostAsJsonAsync(Prices, new { effectiveFrom = DateTimeOffset.UtcNow.AddDays(2), prices })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(reason, problem.GetProperty("errors").GetProperty("prices")[0].GetString());
    }
}
