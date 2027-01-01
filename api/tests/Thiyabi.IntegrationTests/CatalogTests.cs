using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;

namespace Thiyabi.IntegrationTests;

public sealed class CatalogTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private static readonly Guid Boubou = Guid.Parse("01970000-0000-7000-8000-000000000201");
    private static readonly Guid Melhfa = Guid.Parse("01970000-0000-7000-8000-000000000202");
    private static readonly Guid Other = Guid.Parse("01970000-0000-7000-8000-000000000203");

    [Fact]
    public async Task Everyone_sees_the_customer_prices_and_never_the_laundrys()
    {
        var body = await fixture.Api.CreateClient().GetStringAsync("/v1/public/categories");

        var prices = JsonDocument.Parse(body).RootElement.EnumerateArray().Select(c => c.GetProperty("price").GetInt32());
        Assert.Equal([52, 22, 32], prices);
        Assert.DoesNotContain("laundry", body, StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public async Task The_example_order_is_quoted_638()
    {
        var response = await Quote(Items((Boubou, 4), (Melhfa, 5), (Other, 10)));

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var body = await response.Content.ReadAsStringAsync();
        var price = JsonDocument.Parse(body).RootElement;
        Assert.Equal("estimate", price.GetProperty("kind").GetString());
        Assert.Equal(19, price.GetProperty("pieces").GetInt32());
        Assert.Equal(638, price.GetProperty("total").GetInt32());
        Assert.Equal([208, 110, 320], price.GetProperty("lines").EnumerateArray().Select(l => l.GetProperty("amount").GetInt32()));
        Assert.DoesNotContain("laundry", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("margin", body, StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public async Task Nothing_counted_yet_costs_nothing()
    {
        var price = await (await Quote(Items((Boubou, 0)))).Content.ReadFromJsonAsync<JsonElement>();

        Assert.Equal(0, price.GetProperty("total").GetInt32());
        Assert.Empty(price.GetProperty("lines").EnumerateArray());
    }

    [Fact]
    public async Task A_new_price_list_waits_for_its_day()
    {
        var next = Guid.CreateVersion7();
        await using var db = fixture.NewDb();
        db.PriceVersions.Add(new PriceVersion { Id = next, EffectiveFrom = DateTime.UtcNow.AddDays(1), CreatedAt = DateTime.UtcNow });
        db.Prices.Add(new Price { PriceVersionId = next, CategoryId = Boubou, CustomerPrice = 60, LaundryPrice = 55 });
        await db.SaveChangesAsync();
        Assert.Equal(52, await Total((Boubou, 1)));

        await db.PriceVersions.Where(v => v.Id == next)
            .ExecuteUpdateAsync(set => set.SetProperty(v => v.EffectiveFrom, DateTime.UtcNow.AddMinutes(-1)));
        var after = await Total((Boubou, 1));

        await db.PriceVersions.Where(v => v.Id == next).ExecuteDeleteAsync();
        Assert.Equal(60, after);
    }

    [Fact]
    public async Task The_delivery_fee_comes_from_the_settings()
    {
        await using var db = fixture.NewDb();
        db.AppSettings.AddRange(
            new AppSetting { Key = "deliveryFee", Value = "30", UpdatedAt = DateTime.UtcNow },
            new AppSetting { Key = "freeDeliveryFrom", Value = "100", UpdatedAt = DateTime.UtcNow });
        await db.SaveChangesAsync();

        var small = await Total((Boubou, 1));
        var large = await Total((Boubou, 2));

        await db.AppSettings.Where(s => s.Key == "deliveryFee" || s.Key == "freeDeliveryFrom").ExecuteDeleteAsync();
        Assert.Equal(82, small);
        Assert.Equal(104, large);
    }

    [Fact]
    public async Task Wrong_items_are_refused()
    {
        await AssertWrong(new { }, "required");
        await AssertWrong(new { items = new[] { new { categoryId = Boubou } } }, "required");
        await AssertWrong(Items((Boubou, -1)), "quantity:0-500");
        await AssertWrong(Items((Guid.NewGuid(), 1)), "unknown_category");
        await AssertWrong(Items((Boubou, 1), (Boubou, 2)), "duplicate_category");
    }

    [Fact]
    public async Task A_quote_needs_a_customers_token()
    {
        var client = fixture.Api.CreateClient();
        Assert.Equal(HttpStatusCode.Unauthorized, (await client.PostAsJsonAsync("/v1/customer/quotes", Items((Boubou, 1)))).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await Quote(Items((Boubou, 1)), ApiFixture.SidiBrahim, Auth.Apps.Driver)).StatusCode);
    }

    private static object Items(params (Guid Category, int Quantity)[] items) =>
        new { items = items.Select(i => new { categoryId = i.Category, quantity = i.Quantity }) };

    private async Task<int> Total(params (Guid, int)[] items) =>
        (await (await Quote(Items(items))).Content.ReadFromJsonAsync<JsonElement>()).GetProperty("total").GetInt32();

    private async Task AssertWrong(object body, string reason)
    {
        var response = await Quote(body);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal("validation_failed", problem.GetProperty("code").GetString());
        Assert.Equal(reason, problem.GetProperty("errors").GetProperty("items")[0].GetString());
    }

    private Task<HttpResponseMessage> Quote(object body) => Quote(body, ApiFixture.Mariem, Auth.Apps.Customer);

    private async Task<HttpResponseMessage> Quote(object body, Guid userId, string app)
    {
        var (sessions, scope) = fixture.Resolve<Sessions>();
        using (scope)
        {
            var tokens = sessions.Start(userId, app, new DeviceInfo("Itel", "android", "1.0.0"), ip: null);
            await scope.ServiceProvider.GetRequiredService<ThiyabiDb>().SaveChangesAsync();
            var client = fixture.Api.CreateClient();
            client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", tokens.AccessToken);
            return await client.PostAsJsonAsync("/v1/customer/quotes", body);
        }
    }
}
