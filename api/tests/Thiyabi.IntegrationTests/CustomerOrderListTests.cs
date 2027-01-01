using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;

namespace Thiyabi.IntegrationTests;

/// <summary>On the orders of the designs. Mariem has TY-2466 delivered and TY-2481 washing, 638 MRU.</summary>
public sealed class CustomerOrderListTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Path = "/v1/customer/orders";
    private static readonly Guid Fatimetou = Guid.Parse("01970000-0000-7000-8000-000000000033");

    [Fact]
    public async Task The_list_is_newest_first_and_only_yours()
    {
        var all = await Json(await Get(ApiFixture.Mariem, Path));

        Assert.Equal(["TY-2481", "TY-2466"], Codes(all));
        Assert.Equal(JsonValueKind.Null, all.GetProperty("nextCursor").ValueKind);
        var washing = all.GetProperty("items")[0];
        Assert.Equal(19, washing.GetProperty("pieces").GetInt32());
        Assert.Equal(638, washing.GetProperty("total").GetInt32());
        Assert.Equal(["TY-2481"], Codes(await Json(await Get(ApiFixture.Mariem, Path + "?state=open"))));
        Assert.Equal(["TY-2466"], Codes(await Json(await Get(ApiFixture.Mariem, Path + "?state=past"))));
    }

    [Fact]
    public async Task The_cursor_brings_the_next_page_until_it_is_null()
    {
        var first = await Json(await Get(ApiFixture.Mariem, Path + "?limit=1"));
        var cursor = first.GetProperty("nextCursor").GetString();
        var second = await Json(await Get(ApiFixture.Mariem, $"{Path}?limit=1&cursor={cursor}"));

        Assert.Equal(["TY-2481"], Codes(first));
        Assert.Equal(["TY-2466"], Codes(second));
        Assert.Equal(JsonValueKind.Null, second.GetProperty("nextCursor").ValueKind);
        await AssertProblem(await Get(ApiFixture.Mariem, Path + "?state=lost&limit=0&cursor=x"), HttpStatusCode.BadRequest, "validation_failed");
    }

    [Fact]
    public async Task A_counted_order_shows_the_final_price_and_where_it_is()
    {
        var id = await IdOf("TY-2481");

        var order = await Json(await Get(ApiFixture.Mariem, $"{Path}/{id}"));

        Assert.Equal("final", order.GetProperty("price").GetProperty("kind").GetString());
        Assert.Equal(638, order.GetProperty("price").GetProperty("total").GetInt32());
        Assert.Equal(JsonValueKind.Null, order.GetProperty("pickupCode").ValueKind); // the bags are gone
        Assert.Equal(["done", "done", "current", "next", "next"],
            order.GetProperty("timeline").EnumerateArray().Select(s => s.GetProperty("state").GetString()));
        Assert.Empty(order.GetProperty("actions").EnumerateArray());
    }

    [Fact]
    public async Task Cancelling_frees_the_place_and_the_driver()
    {
        var id = await IdOf("TY-2479"); // Fatimetou's, sent to a laundry
        var before = await Json(await Get(Fatimetou, $"{Path}/{id}"));
        Assert.Equal("cancel", before.GetProperty("actions")[0].GetString());
        await using var db = fixture.NewDb();
        var slotId = before.GetProperty("pickup").GetProperty("id").GetGuid();
        var reserved = (await db.Slots.AsNoTracking().SingleAsync(s => s.Id == slotId)).Reserved;

        var cancelled = await Json(await Cancel(Fatimetou, id));

        Assert.Equal("cancelled", cancelled.GetProperty("status").GetString());
        Assert.Empty(cancelled.GetProperty("actions").EnumerateArray());
        Assert.Equal(reserved - 1, (await db.Slots.AsNoTracking().SingleAsync(s => s.Id == slotId)).Reserved);
        Assert.False(await db.Stops.AnyAsync(s => s.OrderId == id && s.Status == "pending"));
        var line = await db.OrderEvents.AsNoTracking().SingleAsync(e => e.OrderId == id && e.ToStatus == "cancelled");
        Assert.Contains("changed_mind", line.Data, StringComparison.Ordinal);

        await AssertProblem(await Cancel(Fatimetou, id), HttpStatusCode.Conflict, "order_locked");
        Assert.Equal(reserved - 1, (await db.Slots.AsNoTracking().SingleAsync(s => s.Id == slotId)).Reserved);
    }

    [Fact]
    public async Task Too_late_someone_elses_and_without_a_reason_are_refused()
    {
        var washing = await IdOf("TY-2481");

        await AssertProblem(await Cancel(ApiFixture.Mariem, washing), HttpStatusCode.Conflict, "order_locked");
        await AssertProblem(await Cancel(ApiFixture.Cheikh, washing), HttpStatusCode.NotFound, "not_found");
        await AssertProblem(await Cancel(ApiFixture.Mariem, washing, reason: " "), HttpStatusCode.BadRequest, "validation_failed");
    }

    [Fact]
    public async Task Home_shows_the_name_the_address_the_next_window_the_prices_and_the_open_orders()
    {
        var response = await Get(ApiFixture.Mariem, "/v1/customer/home");
        var body = await response.Content.ReadAsStringAsync();
        var home = JsonDocument.Parse(body).RootElement;

        Assert.Equal("Mariem", home.GetProperty("firstName").GetString());
        Assert.Equal("Maison", home.GetProperty("defaultAddress").GetProperty("label").GetString());
        Assert.Equal("open", home.GetProperty("nextSlot").GetProperty("state").GetString());
        Assert.Equal(3, home.GetProperty("categories").GetArrayLength());
        Assert.Equal("TY-2481", home.GetProperty("activeOrders")[0].GetProperty("code").GetString());
        Assert.Equal(1, home.GetProperty("activeOrders").GetArrayLength());
        Assert.DoesNotContain("laundryPrice", body, StringComparison.OrdinalIgnoreCase);
        await AssertProblem(await fixture.Api.CreateClient().GetAsync("/v1/customer/home"), HttpStatusCode.Unauthorized, "unauthenticated");
    }

    private static IEnumerable<string?> Codes(JsonElement page) =>
        page.GetProperty("items").EnumerateArray().Select(o => o.GetProperty("code").GetString());

    private async Task<Guid> IdOf(string code)
    {
        await using var db = fixture.NewDb();
        return (await db.Orders.AsNoTracking().SingleAsync(o => o.Code == code)).Id;
    }

    private async Task<HttpResponseMessage> Get(Guid customerId, string path) => await (await ClientOf(customerId)).GetAsync(path);

    private async Task<HttpResponseMessage> Cancel(Guid customerId, Guid orderId, string reason = "changed_mind")
    {
        var client = await ClientOf(customerId);
        client.DefaultRequestHeaders.Add("Idempotency-Key", Guid.NewGuid().ToString());
        return await client.PostAsJsonAsync($"{Path}/{orderId}/cancel", new { reason });
    }

    private static async Task<JsonElement> Json(HttpResponseMessage response)
    {
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return await response.Content.ReadFromJsonAsync<JsonElement>();
    }

    private static async Task AssertProblem(HttpResponseMessage response, HttpStatusCode status, string code)
    {
        Assert.Equal(status, response.StatusCode);
        Assert.Equal(code, (await response.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("code").GetString());
    }

    private async Task<HttpClient> ClientOf(Guid customerId)
    {
        var (sessions, scope) = fixture.Resolve<Sessions>();
        using (scope)
        {
            var tokens = sessions.Start(customerId, Auth.Apps.Customer, new DeviceInfo("Itel", "android", "1.0.0"), ip: null);
            await scope.ServiceProvider.GetRequiredService<ThiyabiDb>().SaveChangesAsync();
            var client = fixture.Api.CreateClient();
            client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", tokens.AccessToken);
            return client;
        }
    }
}
