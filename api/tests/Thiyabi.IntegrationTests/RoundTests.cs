using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;

namespace Thiyabi.IntegrationTests;

/// <summary>Stops made by dispatch and by a ready laundry, and the round as the driver and the admin see it.</summary>
public sealed class RoundTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private static readonly DateOnly Today = DateOnly.FromDateTime(DateTime.UtcNow);

    [Fact]
    public async Task The_seeded_round_of_today_matches_the_orders()
    {
        var driver = await fixture.DriverAsync(ApiFixture.SidiBrahim);
        driver.DefaultRequestHeaders.AcceptLanguage.Add(new StringWithQualityHeaderValue("fr"));

        var round = await driver.GetAsync("/v1/driver/round").Json();

        Assert.Equal(5, round.GetProperty("stops").GetArrayLength());
        Assert.Equal(3, round.GetProperty("remaining").GetInt32());
        Assert.Equal(2, round.GetProperty("done").GetInt32());
        Assert.Equal(328, round.GetProperty("cashOnHand").GetInt32());
        var first = round.GetProperty("stops")[0];
        Assert.Equal("TY-2477", first.GetProperty("orderCode").GetString());
        Assert.Equal("Aminetou Ba", first.GetProperty("title").GetString());
        Assert.Equal("Teyarett", first.GetProperty("zone").GetProperty("fr").GetString());
        Assert.Equal(2, first.GetProperty("bags").GetInt32());
        var laundry = round.GetProperty("stops")[1];
        Assert.Equal("En-Nour", laundry.GetProperty("title").GetString());
        Assert.Equal(JsonValueKind.Null, laundry.GetProperty("zone").ValueKind);
    }

    [Fact]
    public async Task A_stop_has_what_the_door_needs_and_nothing_about_the_margin()
    {
        var admin = await fixture.AdminAsync("dispatcher");
        var driverId = await fixture.NewDriverAsync();
        var driver = await fixture.DriverAsync(driverId);
        var order = await fixture.DispatchedAsync(admin, driverId);

        var pickup = await driver.GetAsync($"/v1/driver/stops/{await fixture.StopAsync(order, "pickup")}").Json();
        var dropoff = await driver.GetAsync($"/v1/driver/stops/{await fixture.StopAsync(order, "laundry_dropoff")}").Json();

        Assert.Equal("Porte bleue", pickup.GetProperty("note").GetString());
        Assert.StartsWith("+222", pickup.GetProperty("contact").GetProperty("phone").GetString(), StringComparison.Ordinal);
        Assert.Equal(2, pickup.GetProperty("expectedBags").GetInt32());
        Assert.Empty(pickup.GetProperty("bagLetters").EnumerateArray());
        Assert.True(pickup.GetProperty("codeRequired").GetBoolean());
        Assert.Equal(JsonValueKind.Null, pickup.GetProperty("amountDue").ValueKind);
        Assert.Equal("النور", dropoff.GetProperty("contact").GetProperty("name").GetString());
        Assert.False(dropoff.GetProperty("codeRequired").GetBoolean());
        Assert.NotEqual(JsonValueKind.Null, dropoff.GetProperty("laundryDueAt").ValueKind);
        foreach (var secret in new[] { "margin", "laundryCost", "pickupCode", "1234", "5678" })
        {
            Assert.DoesNotContain(secret, pickup.GetRawText() + dropoff.GetRawText(), StringComparison.Ordinal);
        }

        var other = await fixture.DriverAsync(ApiFixture.SidiBrahim);
        await other.GetAsync($"/v1/driver/stops/{pickup.GetProperty("id").GetGuid()}").Problem(HttpStatusCode.Forbidden, "not_your_stop");
        await other.GetAsync($"/v1/driver/stops/{Guid.NewGuid()}").Problem(HttpStatusCode.NotFound, "not_found");
    }

    [Fact]
    public async Task An_order_for_another_day_is_seen_at_once()
    {
        var admin = await fixture.AdminAsync("dispatcher");
        var driverId = await fixture.NewDriverAsync();
        var driver = await fixture.DriverAsync(driverId);
        var order = await fixture.DispatchedAsync(admin, driverId);
        await using (var db = fixture.NewDb())
        {
            await db.Stops.Where(s => s.OrderId == order).ExecuteUpdateAsync(set => set.SetProperty(s => s.Day, Today.AddDays(2)));
        }

        Assert.Empty((await driver.GetAsync("/v1/driver/round").Json()).GetProperty("stops").EnumerateArray());
        var coming = Assert.Single((await driver.GetAsync("/v1/driver/rounds").Json()).EnumerateArray());

        Assert.Equal(Today.AddDays(2).ToString("yyyy-MM-dd"), coming.GetProperty("day").GetString());
        Assert.Equal(["pickup", "laundry_dropoff"], coming.GetProperty("stops").EnumerateArray().Select(s => s.GetProperty("type").GetString()));
        var other = await fixture.DriverAsync(await fixture.NewDriverAsync());
        Assert.Empty((await other.GetAsync("/v1/driver/rounds").Json()).EnumerateArray());
    }

    [Fact]
    public async Task What_was_not_done_yesterday_opens_the_round_of_today()
    {
        var admin = await fixture.AdminAsync("dispatcher");
        var driverId = await fixture.NewDriverAsync();
        var late = await fixture.DispatchedAsync(admin, driverId);
        await using (var db = fixture.NewDb())
        {
            await db.Stops.Where(s => s.OrderId == late).ExecuteUpdateAsync(set => set.SetProperty(s => s.Day, Today.AddDays(-1)));
        }

        await fixture.DispatchedAsync(admin, driverId);

        var round = await (await fixture.DriverAsync(driverId)).GetAsync("/v1/driver/round").Json();

        Assert.Equal(4, round.GetProperty("remaining").GetInt32());
        Assert.Equal(await fixture.StopAsync(late, "pickup"), round.GetProperty("stops")[0].GetProperty("id").GetGuid());
        Assert.Equal([1, 2, 3, 4], round.GetProperty("stops").EnumerateArray().Select(s => s.GetProperty("position").GetInt32()));
    }

    [Fact]
    public async Task A_ready_laundry_plans_its_own_way_back_with_the_same_driver()
    {
        var admin = await fixture.AdminAsync("owner");
        var driverId = await fixture.NewDriverAsync();
        var order = await fixture.DispatchedAsync(admin, driverId);

        var ready = await admin.PutAtAsync(order, "ready");

        Assert.Contains("plan_delivery", ready.GetProperty("actions").EnumerateArray().Select(a => a.GetString()));
        await using (var db = fixture.NewDb())
        {
            var back = await db.Stops.AsNoTracking().Include(s => s.Order).Where(s => s.OrderId == order && s.Status == "pending").OrderBy(s => s.Position).ToListAsync();
            Assert.Equal(["laundry_collect", "delivery"], back.Select(s => s.Type));
            Assert.All(back, s => Assert.Equal(driverId, s.DriverId));
            Assert.Equal(back[1].Order.ReturnDueAt, back[1].WindowTo);
        }

        // Dispatch chooses someone else, for tomorrow.
        var other = await fixture.NewDriverAsync();
        var planned = await admin.Once($"/v1/admin/orders/{order}/delivery", new { driverId = other, day = Today.AddDays(1) }).Json();
        Assert.Equal("ready", planned.GetProperty("status").GetString());
        var round = await admin.GetAsync($"/v1/admin/rounds/{other}/{Today.AddDays(1):yyyy-MM-dd}").Json();
        Assert.Equal(2, round.GetProperty("remaining").GetInt32());

        var past = await admin.Once($"/v1/admin/orders/{order}/delivery", new { driverId = Guid.NewGuid(), day = Today.AddDays(-1) })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["day", "driverId"], past.Fields());
        var early = await fixture.DispatchedAsync(admin, driverId);
        await admin.Once($"/v1/admin/orders/{early}/delivery", new { driverId, day = Today }).Problem(HttpStatusCode.Conflict, "invalid_transition");

        // Back to washing: nobody should fetch it.
        await admin.PutAtAsync(order, "washing");
        Assert.Equal(0, (await admin.GetAsync($"/v1/admin/rounds/{other}/{Today.AddDays(1):yyyy-MM-dd}").Json()).GetProperty("remaining").GetInt32());
    }

    [Fact]
    public async Task Dispatch_reorders_a_round_unless_it_changed_or_makes_no_sense()
    {
        var admin = await fixture.AdminAsync("dispatcher");
        var driverId = await fixture.NewDriverAsync();
        await fixture.DispatchedAsync(admin, driverId);
        await fixture.DispatchedAsync(admin, driverId);
        var path = $"/v1/admin/rounds/{driverId}/{Today:yyyy-MM-dd}";
        var round = await admin.GetAsync(path).Json();
        var ids = round.GetProperty("stops").EnumerateArray().Select(s => s.GetProperty("id").GetGuid()).ToList();
        var version = round.GetProperty("version").GetInt32();
        Assert.Equal(
            ["pickup", "pickup", "laundry_dropoff", "laundry_dropoff"],
            round.GetProperty("stops").EnumerateArray().Select(s => s.GetProperty("type").GetString())); // one visit to the laundry
        List<Guid> both = [ids[0], ids[2], ids[1], ids[3]]; // dispatch may still want one after the other

        var changed = await admin.PutAsJsonAsync(path, new { stopIds = both, version }).Json();

        Assert.Equal(both, changed.GetProperty("stops").EnumerateArray().Select(s => s.GetProperty("id").GetGuid()).ToList());
        await admin.PutAsJsonAsync(path, new { stopIds = ids, version }).Problem(HttpStatusCode.Conflict, "round_changed");
        var fresh = changed.GetProperty("version").GetInt32();
        await admin.PutAsJsonAsync(path, new { stopIds = ids.Take(3), version = fresh }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        List<Guid> backwards = [ids[2], ids[0], ids[1], ids[3]];
        await admin.PutAsJsonAsync(path, new { stopIds = backwards, version = fresh }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        await admin.GetAsync($"/v1/admin/rounds/{Guid.NewGuid()}/{Today:yyyy-MM-dd}").Problem(HttpStatusCode.NotFound, "not_found");
        await (await fixture.AdminAsync("support")).GetAsync(path).Problem(HttpStatusCode.Forbidden, "forbidden");
    }
}
