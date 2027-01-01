using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;

namespace Thiyabi.IntegrationTests;

/// <summary>The laundry app: receive, count, ready, and what a laundry must never see.</summary>
public sealed class LaundryTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Jobs = "/v1/laundry/jobs";
    private static readonly string[] Two = ["A", "B"];

    [Fact]
    public async Task An_order_is_received_counted_and_ready_and_the_driver_comes_back()
    {
        var (_, driver, laundry, order) = await PickedUp();
        var job = await laundry.GetAsync($"{Jobs}/{order}").Json();
        Assert.Equal("incoming", State(job));
        Assert.Equal(Two, job.GetProperty("bagLetters").EnumerateArray().Select(l => l.GetString()));
        Assert.Equal(JsonValueKind.Null, job.GetProperty("categories")[0].GetProperty("quantity").ValueKind);

        await Do(laundry, order, "count", new { items = TestOrders.Count() }).Problem(HttpStatusCode.Conflict, "invalid_transition"); // receive first
        await Do(laundry, order, "receive", new { bagLetters = new[] { "A" } }).Problem(HttpStatusCode.UnprocessableEntity, "bags_mismatch");
        Assert.Equal("to_count", State(await Do(laundry, order, "receive", new { bagLetters = Two }).Json()));

        // The driver's stop is over; what his phone sends later changes nothing.
        var stop = await fixture.StopAsync(order, "laundry_dropoff");
        var late = await driver.Once($"/v1/driver/stops/{stop}/dropoff", new { bagLetters = Two, occurredAt = DateTimeOffset.UtcNow }).Json();
        Assert.Equal("done", late.GetProperty("stop").GetProperty("status").GetString());

        await Do(laundry, order, "ready").Problem(HttpStatusCode.Conflict, "invalid_transition"); // count first
        await Do(laundry, order, "count", new { items = Array.Empty<object>() }).Problem(HttpStatusCode.UnprocessableEntity, "count_empty");
        var counted = await Do(laundry, order, "count", new { items = TestOrders.Count() }).Json();
        Assert.Equal("washing", State(counted));
        Assert.Equal(19, counted.GetProperty("pieces").GetInt32());
        Assert.Equal(600, counted.GetProperty("amount").GetInt32()); // never the customer's 638
        Assert.Equal(JsonValueKind.Null, counted.GetProperty("collectionCode").ValueKind);

        var ready = await Do(laundry, order, "ready").Json();
        Assert.Equal("ready", State(ready));
        Assert.Equal(TestOrders.LaundryCode, ready.GetProperty("collectionCode").GetString());
        Assert.Equal("ready", State(await Do(laundry, order, "ready").Json())); // twice changes nothing

        await using (var db = fixture.NewDb())
        {
            Assert.Equal(1, await db.LedgerEntries.CountAsync(e => e.OrderId == order && e.Type == "laundry_earned"));
            Assert.Equal(638, (await db.Orders.AsNoTracking().SingleAsync(o => o.Id == order)).Total);
        }

        var collect = await fixture.StopAsync(order, "laundry_collect");
        await driver.Once($"/v1/driver/stops/{collect}/collect",
            new { bagLetters = Two, code = TestOrders.LaundryCode, occurredAt = DateTimeOffset.UtcNow }).Json();
        Assert.DoesNotContain(order, await Ids(laundry, Jobs));
        Assert.Contains(order, await Ids(laundry, $"{Jobs}?state=collected"));
    }

    [Fact]
    public async Task A_job_never_shows_the_customer_or_his_price()
    {
        var (_, _, laundry, order) = await PickedUp();
        await Do(laundry, order, "receive", new { bagLetters = Two }).Json();
        await Do(laundry, order, "count", new { items = TestOrders.Count() }).Json();
        string name, phone, address;
        await using (var db = fixture.NewDb())
        {
            var row = await db.Orders.AsNoTracking().SingleAsync(o => o.Id == order);
            (name, phone, address) = (row.ContactName, row.ContactPhone, row.AddressLine);
        }

        foreach (var path in new[] { Jobs, $"{Jobs}/{order}", $"{Jobs}?state=washing" })
        {
            var text = await laundry.GetStringAsync(path);
            Assert.Contains(order.ToString(), text, StringComparison.Ordinal);
            foreach (var secret in new[] { name, phone[4..], address, "638", TestOrders.PickupCode, "contact", "customer", "zone", "location" })
            {
                Assert.DoesNotContain($"\"{secret}", text, StringComparison.OrdinalIgnoreCase);
            }

            Assert.DoesNotContain(":638", text, StringComparison.Ordinal);
            Assert.DoesNotContain(phone[4..], text, StringComparison.Ordinal);
        }
    }

    [Fact]
    public async Task An_order_of_another_laundry_does_not_exist()
    {
        var (_, _, _, order) = await PickedUp();
        var other = await fixture.LaundryAsync(TestOrders.AtAlBaraka);

        await other.GetAsync($"{Jobs}/{order}").Problem(HttpStatusCode.NotFound, "not_found");
        await Do(other, order, "receive", new { bagLetters = Two }).Problem(HttpStatusCode.NotFound, "not_found");
        await Do(other, order, "count", new { items = TestOrders.Count() }).Problem(HttpStatusCode.NotFound, "not_found");
        await Do(other, order, "ready").Problem(HttpStatusCode.NotFound, "not_found");
        await Do(other, order, "issues", new { type = "stain", description = "x" }).Problem(HttpStatusCode.NotFound, "not_found");
        Assert.DoesNotContain(order, await Ids(other, Jobs));
        await (await fixture.DriverAsync(ApiFixture.SidiBrahim)).GetAsync(Jobs).Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    [Fact]
    public async Task A_count_is_corrected_for_fifteen_minutes()
    {
        var (_, _, laundry, order) = await PickedUp();
        await Do(laundry, order, "receive", new { bagLetters = Two }).Json();
        var first = await Do(laundry, order, "count", new { items = TestOrders.Count() }).Json();
        Assert.Equal(JsonValueKind.String, first.GetProperty("countEditableUntil").ValueKind);
        var boubou = first.GetProperty("categories").EnumerateArray().First(c => c.GetProperty("quantity").GetInt32() == 4).GetProperty("id").GetGuid();

        var fixedOnce = await Do(laundry, order, "count", new { items = new[] { new { categoryId = boubou, quantity = 2 } }, note = "Deux de trop" }).Json();

        Assert.Equal(2, fixedOnce.GetProperty("pieces").GetInt32());
        Assert.Equal(100, fixedOnce.GetProperty("amount").GetInt32());
        Assert.Equal(first.GetProperty("countEditableUntil").GetDateTime(), fixedOnce.GetProperty("countEditableUntil").GetDateTime()); // no extra time
        await Do(laundry, order, "count", new { items = new[] { new { categoryId = Guid.NewGuid(), quantity = 2 } } })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");

        await using (var db = fixture.NewDb())
        {
            Assert.Equal(1, await db.OrderEvents.CountAsync(e => e.OrderId == order && e.Type == "count_corrected"));
            await db.Database.ExecuteSqlInterpolatedAsync($"update orders set counted_at = counted_at - interval '16 minutes' where id = {order}");
        }

        await Do(laundry, order, "count", new { items = TestOrders.Count() }).Problem(HttpStatusCode.Conflict, "count_locked");
        Assert.Equal(JsonValueKind.Null, (await laundry.GetAsync($"{Jobs}/{order}").Json()).GetProperty("countEditableUntil").ValueKind);
    }

    [Fact]
    public async Task A_stain_is_noted_with_its_photo_and_wrong_bags_stop_the_order()
    {
        var (admin, _, laundry, order) = await PickedUp();
        var file = (await laundry.PostAsJsonAsync("/v1/files", new { purpose = "issue_photo", contentType = "image/jpeg", sizeBytes = 8 })
            .Json(HttpStatusCode.Created)).GetProperty("fileId").GetGuid();

        await Do(laundry, order, "receive", new { bagLetters = Two }).Json();
        var stain = await Do(laundry, order, "issues", new { type = "stain", description = "Café sur la manche", pieces = 1, fileIds = new[] { file } })
            .Json(HttpStatusCode.Created);
        Assert.Equal("stain", stain.GetProperty("type").GetString());
        Assert.False((await laundry.GetAsync($"{Jobs}/{order}").Json()).GetProperty("onHold").GetBoolean());

        await Do(laundry, order, "issues", new { type = "wrong_bag", description = "Pas nos sceaux" }).Json(HttpStatusCode.Created);
        Assert.True((await laundry.GetAsync($"{Jobs}/{order}").Json()).GetProperty("onHold").GetBoolean());
        await Do(laundry, order, "count", new { items = TestOrders.Count() }).Problem(HttpStatusCode.Conflict, "invalid_transition");

        var seen = await admin.GetAsync($"/v1/admin/orders/{order}").Json();
        Assert.Equal(["stain", "wrong_bag"], seen.GetProperty("issues").EnumerateArray().Select(i => i.GetProperty("type").GetString()));
        var fields = (await Do(laundry, order, "issues", new { type = "x", pieces = 0 }).Problem(HttpStatusCode.BadRequest, "validation_failed")).Fields();
        Assert.Equal(["description", "pieces", "type"], fields);
    }

    [Fact]
    public async Task A_price_far_over_the_estimate_is_flagged_once()
    {
        var (admin, _, laundry, order) = await PickedUp();
        await using (var db = fixture.NewDb())
        {
            await db.Database.ExecuteSqlInterpolatedAsync($"update orders set estimated_total = 500 where id = {order}");
        }

        await Do(laundry, order, "receive", new { bagLetters = Two }).Json();
        await Do(laundry, order, "count", new { items = TestOrders.Count() }).Json(); // 638
        await Do(laundry, order, "count", new { items = TestOrders.Count() }).Json();

        var issue = Assert.Single((await admin.GetAsync($"/v1/admin/orders/{order}").Json()).GetProperty("issues").EnumerateArray());
        Assert.Equal("price", issue.GetProperty("type").GetString());
    }

    [Fact]
    public async Task A_laundry_stops_and_restarts_new_jobs()
    {
        var laundry = await fixture.LaundryAsync(TestOrders.AtAlBaraka);
        var me = await laundry.GetAsync("/v1/laundry/me").Json();
        Assert.Equal("Al-Baraka", me.GetProperty("name").GetProperty("fr").GetString());
        Assert.Equal(100, me.GetProperty("dailyCapacity").GetInt32());

        Assert.False((await laundry.PutAsJsonAsync("/v1/laundry/availability", new { acceptingJobs = false }).Json()).GetProperty("acceptingJobs").GetBoolean());
        var admin = await fixture.AdminAsync("owner");
        var order = await fixture.NewOrderAsync();
        var refused = await admin.DispatchAsync(order, TestOrders.AlBaraka, await fixture.NewDriverAsync());
        Assert.Equal(HttpStatusCode.Conflict, refused.StatusCode);
        Assert.True((await laundry.PutAsJsonAsync("/v1/laundry/availability", new { acceptingJobs = true }).Json()).GetProperty("acceptingJobs").GetBoolean());
        await laundry.PutAsJsonAsync("/v1/laundry/availability", new { }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        await laundry.GetAsync($"{Jobs}?state=lost").Problem(HttpStatusCode.BadRequest, "validation_failed");
    }

    [Fact]
    public async Task A_sign_in_comes_after_the_contract_and_its_PIN_is_changed_first()
    {
        var admin = await fixture.AdminAsync("owner");
        var phone = $"+2223{Random.Shared.Next(1_000_000, 9_999_999)}";
        var users = $"/v1/admin/laundries/{TestOrders.EnNour}/users";

        var made = await admin.PostAsJsonAsync(users, new { fullName = "Khadija", phone }).Json(HttpStatusCode.Created);
        var pin = made.GetProperty("temporaryPin").GetString();
        var id = made.GetProperty("userId").GetGuid();

        var listed = (await admin.GetAsync(users).Json()).EnumerateArray().Single(u => u.GetProperty("id").GetGuid() == id);
        Assert.True(listed.GetProperty("mustChangePin").GetBoolean());
        Assert.Equal(phone, listed.GetProperty("phone").GetString());
        var signedIn = await fixture.Api.CreateClient().PostAsJsonAsync("/v1/auth/pin", new
        {
            app = "laundry",
            phone,
            pin,
            device = new { name = "Itel", platform = "android", appVersion = "1.0.0" },
        }).Json();
        Assert.True(signedIn.GetProperty("mustChangePin").GetBoolean());
        var client = fixture.WithToken(signedIn.GetProperty("tokens").GetProperty("accessToken").GetString()!);
        await client.GetAsync("/v1/laundry/me").Problem(HttpStatusCode.Forbidden, "forbidden");
        Assert.Equal(HttpStatusCode.NoContent, (await client.PostAsJsonAsync("/v1/auth/pin/change", new { currentPin = pin, newPin = "482913" })).StatusCode);
        Assert.Equal("En-Nour", (await client.GetAsync("/v1/laundry/me").Json()).GetProperty("name").GetProperty("fr").GetString());

        Assert.Equal(["phone"], (await admin.PostAsJsonAsync(users, new { fullName = "Une autre", phone }).Problem(HttpStatusCode.BadRequest, "validation_failed")).Fields());
        var unsigned = await admin.PostAsJsonAsync("/v1/admin/laundries/01970000-0000-7000-8000-000000000403/users", new { fullName = "Sans contrat", phone = "+22237777777" })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["contractSignedOn"], unsigned.Fields());
        await admin.GetAsync($"/v1/admin/laundries/{Guid.NewGuid()}/users").Problem(HttpStatusCode.NotFound, "not_found");
        await (await fixture.AdminAsync("support")).GetAsync(users).Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    private async Task<(HttpClient Admin, HttpClient Driver, HttpClient Laundry, Guid Order)> PickedUp()
    {
        var admin = await fixture.AdminAsync("owner");
        var driverId = await fixture.NewDriverAsync();
        var driver = await fixture.DriverAsync(driverId);
        var order = await fixture.DispatchedAsync(admin, driverId);
        var stop = await fixture.StopAsync(order, "pickup");
        await driver.Once($"/v1/driver/stops/{stop}/start", new { occurredAt = DateTimeOffset.UtcNow }).Json();
        await driver.Once($"/v1/driver/stops/{stop}/pickup",
            new { bagLetters = Two, code = TestOrders.PickupCode, occurredAt = DateTimeOffset.UtcNow }).Json();
        return (admin, driver, await fixture.LaundryAsync(TestOrders.AtEnNour), order);
    }

    private static Task<HttpResponseMessage> Do(HttpClient laundry, Guid order, string action, object? body = null) =>
        laundry.Once($"{Jobs}/{order}/{action}", body ?? new { });

    private static string? State(JsonElement job) => job.GetProperty("state").GetString();

    private static async Task<List<Guid>> Ids(HttpClient laundry, string path) =>
        [.. (await laundry.GetAsync(path).Json()).EnumerateArray().Select(j => j.GetProperty("orderId").GetGuid())];
}
