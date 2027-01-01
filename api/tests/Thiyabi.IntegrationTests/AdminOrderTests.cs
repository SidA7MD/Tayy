using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;

namespace Thiyabi.IntegrationTests;

/// <summary>On the orders of the designs: one in each state.</summary>
public sealed class AdminOrderTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Path = "/v1/admin/orders";

    [Fact]
    public async Task The_table_is_newest_first_with_pages()
    {
        var admin = await fixture.AdminAsync("finance");

        var first = await admin.GetAsync($"{Path}?limit=3").Json();
        var second = await admin.GetAsync($"{Path}?limit=3&cursor={first.GetProperty("nextCursor").GetString()}").Json();

        Assert.Equal(["TY-2482", "TY-2481", "TY-2479"], Codes(first));
        Assert.Equal(["TY-2477", "TY-2470", "TY-2468"], Codes(second));
        var washing = first.GetProperty("items")[1];
        Assert.Equal(638, washing.GetProperty("total").GetInt32());
        Assert.True(washing.GetProperty("totalIsFinal").GetBoolean());
        var waiting = first.GetProperty("items")[0];
        Assert.Equal(412, waiting.GetProperty("total").GetInt32());
        Assert.False(waiting.GetProperty("totalIsFinal").GetBoolean());
        Assert.Equal(JsonValueKind.Null, waiting.GetProperty("laundry").ValueKind);
    }

    [Theory]
    [InlineData("status=washing", "TY-2481")]
    [InlineData("status=washing,picked_up", "TY-2481 TY-2477")]
    [InlineData("q=2481", "TY-2481")]
    [InlineData("q=ty-2468", "TY-2468")]
    [InlineData("q=mariem", "TY-2481 TY-2466")]
    [InlineData("q=22 00 00 31", "TY-2481 TY-2466")]
    [InlineData("q=100%25", "")]
    [InlineData("status=placed&q=mariem", "")]
    public async Task Filters_and_search_find_the_right_orders(string query, string codes)
    {
        var page = await (await fixture.AdminAsync("support")).GetAsync($"{Path}?{query}").Json();

        Assert.Equal(codes.Split(' ', StringSplitOptions.RemoveEmptyEntries), Codes(page));
    }

    [Fact]
    public async Task Filters_by_day_laundry_and_driver()
    {
        var admin = await fixture.AdminAsync("owner");
        await using var db = fixture.NewDb();
        var washing = await db.Orders.AsNoTracking().SingleAsync(o => o.Code == "TY-2481");
        var stop = await db.Stops.AsNoTracking().FirstAsync(s => s.OrderId == washing.Id);

        Assert.Contains("TY-2481", Codes(await admin.GetAsync($"{Path}?day={washing.PickupFrom:yyyy-MM-dd}").Json()));
        Assert.DoesNotContain("TY-2481", Codes(await admin.GetAsync($"{Path}?day={washing.PickupFrom.AddDays(5):yyyy-MM-dd}").Json()));
        Assert.Contains("TY-2481", Codes(await admin.GetAsync($"{Path}?laundryId={washing.LaundryId}").Json()));
        Assert.Contains("TY-2481", Codes(await admin.GetAsync($"{Path}?driverId={stop.DriverId}").Json()));
        Assert.Empty(Codes(await admin.GetAsync($"{Path}?driverId={Guid.NewGuid()}").Json()));
    }

    [Fact]
    public async Task The_late_filter_and_the_late_mark_agree()
    {
        var admin = await fixture.AdminAsync("owner");

        var all = await admin.GetAsync($"{Path}?limit=100").Json();
        var late = await admin.GetAsync($"{Path}?limit=100&status=late").Json();

        Assert.Equal(all.GetProperty("items").EnumerateArray().Where(o => o.GetProperty("late").GetBoolean())
            .Select(o => o.GetProperty("code").GetString()), Codes(late));
        Assert.DoesNotContain("TY-2466", Codes(late)); // delivered
        Assert.DoesNotContain("TY-2470", Codes(late)); // cancelled
    }

    [Fact]
    public async Task Wrong_filters_are_refused()
    {
        var problem = await (await fixture.AdminAsync("owner")).GetAsync($"{Path}?status=lost&limit=0&cursor=x")
            .Problem(HttpStatusCode.BadRequest, "validation_failed");

        Assert.Equal(["cursor", "limit", "status"], problem.Fields());
    }

    [Fact]
    public async Task The_panel_shows_both_prices_the_margin_and_the_load()
    {
        var order = await (await fixture.AdminAsync("owner")).GetAsync($"{Path}/{await IdOf("TY-2481")}").Json();

        Assert.Equal("Mariem Ahmed", order.GetProperty("customer").GetProperty("name").GetString());
        Assert.Equal(638, order.GetProperty("price").GetProperty("total").GetInt32());
        Assert.Equal(600, order.GetProperty("laundryCost").GetInt32());
        Assert.Equal(38, order.GetProperty("margin").GetInt32());
        Assert.Equal(JsonValueKind.Null, order.GetProperty("pickupCode").ValueKind); // the bags are collected
        Assert.Equal(["A", "B"], order.GetProperty("bagLetters").EnumerateArray().Select(l => l.GetString()));
        Assert.NotEqual(0, order.GetProperty("laundry").GetProperty("load").GetInt32());
        Assert.NotEmpty(order.GetProperty("version").GetString()!);
        Assert.Equal(["correct", "adjust_price"], order.GetProperty("actions").EnumerateArray().Select(a => a.GetString()));
    }

    [Fact]
    public async Task Before_the_count_the_margin_comes_from_the_estimate()
    {
        var order = await (await fixture.AdminAsync("owner")).GetAsync($"{Path}/{await IdOf("TY-2482")}").Json();

        // 3 boubous and 8 others: 412 for the customer, 390 for the laundry.
        Assert.Equal("estimate", order.GetProperty("price").GetProperty("kind").GetString());
        Assert.Equal(390, order.GetProperty("laundryCost").GetInt32());
        Assert.Equal(22, order.GetProperty("margin").GetInt32());
        Assert.Equal(JsonValueKind.Null, order.GetProperty("laundry").ValueKind);
        Assert.Contains("cancel", order.GetProperty("actions").EnumerateArray().Select(a => a.GetString()));
    }

    [Fact]
    public async Task Finance_reads_but_gets_no_button_and_cannot_cancel()
    {
        var finance = await fixture.AdminAsync("finance");
        var id = await IdOf("TY-2482");

        var order = await finance.GetAsync($"{Path}/{id}").Json();
        Assert.Empty(order.GetProperty("actions").EnumerateArray());
        Assert.Equal(JsonValueKind.Null, order.GetProperty("pickupCode").ValueKind);
        await Cancel(finance, id).Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    [Fact]
    public async Task Support_cancels_before_the_driver_sets_off_and_the_history_says_who()
    {
        var support = await fixture.AdminAsync("support");
        var id = await IdOf("TY-2479");
        await SetStatus(id, "pickup_en_route");
        await Cancel(support, id).Problem(HttpStatusCode.Forbidden, "forbidden");

        await SetStatus(id, "dispatched");
        var cancelled = await Cancel(support, id).Json();

        Assert.Equal("cancelled", cancelled.GetProperty("status").GetString());
        await Cancel(support, id).Problem(HttpStatusCode.Conflict, "already_cancelled");
        var last = (await support.GetAsync($"{Path}/{id}/events").Json()).EnumerateArray().Single(e => e.GetProperty("toStatus").GetString() == "cancelled");
        Assert.Equal("Admin support", last.GetProperty("actor").GetString());
        Assert.Equal("admin", last.GetProperty("actorKind").GetString());
        Assert.Equal("Client injoignable", last.GetProperty("data").GetProperty("reason").GetString());
    }

    [Fact]
    public async Task Collected_bags_an_unknown_order_and_a_missing_reason_are_refused()
    {
        var owner = await fixture.AdminAsync("owner");

        await Cancel(owner, await IdOf("TY-2477")).Problem(HttpStatusCode.Conflict, "order_locked");
        await Cancel(owner, Guid.NewGuid()).Problem(HttpStatusCode.NotFound, "not_found");
        await Cancel(owner, await IdOf("TY-2477"), reason: "").Problem(HttpStatusCode.BadRequest, "validation_failed");
        await owner.GetAsync($"{Path}/{Guid.NewGuid()}").Problem(HttpStatusCode.NotFound, "not_found");
        await owner.GetAsync($"{Path}/{Guid.NewGuid()}/events").Problem(HttpStatusCode.NotFound, "not_found");
    }

    [Fact]
    public async Task A_customer_never_reaches_the_admin_side()
    {
        var customer = await fixture.CustomerAsync(ApiFixture.Mariem);

        await customer.GetAsync(Path).Problem(HttpStatusCode.Unauthorized, "unauthenticated");
        await fixture.Api.CreateClient().GetAsync(Path).Problem(HttpStatusCode.Unauthorized, "unauthenticated");
    }

    private static IEnumerable<string?> Codes(JsonElement page) =>
        page.GetProperty("items").EnumerateArray().Select(o => o.GetProperty("code").GetString());

    private static Task<HttpResponseMessage> Cancel(HttpClient admin, Guid orderId, string reason = "Client injoignable")
    {
        var request = new HttpRequestMessage(HttpMethod.Post, $"{Path}/{orderId}/cancel") { Content = JsonContent.Create(new { reason }) };
        request.Headers.Add("Idempotency-Key", Guid.NewGuid().ToString());
        return admin.SendAsync(request);
    }

    private async Task<Guid> IdOf(string code)
    {
        await using var db = fixture.NewDb();
        return (await db.Orders.AsNoTracking().SingleAsync(o => o.Code == code)).Id;
    }

    private async Task SetStatus(Guid id, string status)
    {
        await using var db = fixture.NewDb();
        await db.Orders.Where(o => o.Id == id).ExecuteUpdateAsync(set => set.SetProperty(o => o.Status, status));
    }
}
