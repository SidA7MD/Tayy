using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;

namespace Thiyabi.IntegrationTests;

/// <summary>What a driver does at the door and at the laundry, with and without network, and when it goes wrong.</summary>
public sealed class StopTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private static readonly string[] Two = ["A", "B"];

    [Fact]
    public async Task An_order_travels_from_the_customer_to_the_laundry_and_back()
    {
        var (admin, driver, driverId, order) = await Ready();

        var started = await Do(driver, order, "pickup", "start").Json();
        Assert.Equal("en_route", Status(started));
        Assert.Equal("pickup_en_route", await StateOf(order));
        await Do(driver, order, "pickup", "arrive").Json();
        var picked = await Do(driver, order, "pickup", "pickup", new { bagLetters = Two, code = TestOrders.PickupCode, occurredAt = Now() }).Json();

        Assert.Equal("done", Status(picked));
        Assert.Equal(1, picked.GetProperty("remaining").GetInt32());
        Assert.Equal(await fixture.StopAsync(order, "laundry_dropoff"), picked.GetProperty("nextStopId").GetGuid());
        Assert.Equal(JsonValueKind.Null, picked.GetProperty("stop").GetProperty("contact").GetProperty("phone").ValueKind); // privacy
        Assert.Equal("picked_up", await StateOf(order));

        await Do(driver, order, "laundry_dropoff", "dropoff", new { bagLetters = new[] { "A" }, occurredAt = Now() })
            .Problem(HttpStatusCode.UnprocessableEntity, "bags_mismatch");
        var left = await Do(driver, order, "laundry_dropoff", "dropoff", new { bagLetters = Two, occurredAt = Now() }).Json();
        Assert.Equal("handed_over", Status(left));
        Assert.Equal("picked_up", await StateOf(order)); // the laundry confirms on its side

        await admin.PutAtAsync(order, "ready");
        await Do(driver, order, "delivery", "start").Problem(HttpStatusCode.Conflict, "invalid_transition"); // the bags are still there
        await Do(driver, order, "laundry_collect", "collect", new { bagLetters = Two, code = "0000", occurredAt = Now() })
            .Problem(HttpStatusCode.UnprocessableEntity, "code_wrong");
        await Do(driver, order, "laundry_collect", "collect", new { bagLetters = Two, code = TestOrders.LaundryCode, occurredAt = Now() }).Json();
        Assert.Equal("out_for_delivery", await StateOf(order));

        var door = await Do(driver, order, "delivery", "start").Json();
        Assert.Equal(638, door.GetProperty("stop").GetProperty("amountDue").GetInt32());
        Assert.Equal(19, door.GetProperty("stop").GetProperty("pieces").GetInt32());
        await Do(driver, order, "delivery", "deliver", new { method = "cash", amount = 600, occurredAt = Now() })
            .Problem(HttpStatusCode.UnprocessableEntity, "amount_mismatch");
        await Do(driver, order, "delivery", "deliver", new { method = "already_paid", amount = 638, occurredAt = Now() })
            .Problem(HttpStatusCode.UnprocessableEntity, "amount_mismatch");
        var paid = await Do(driver, order, "delivery", "deliver", new { method = "cash", amount = 638, occurredAt = Now() }).Json();

        Assert.Equal(638, paid.GetProperty("cashOnHand").GetInt32());
        Assert.Equal("delivered", await StateOf(order));
        await using var db = fixture.NewDb();
        Assert.Equal("paid", (await db.Orders.AsNoTracking().SingleAsync(o => o.Id == order)).PaymentStatus);
        Assert.True(await db.OrderBags.Where(b => b.OrderId == order).AllAsync(b => b.HeldBy == "customer"));
        Assert.Equal(3, await db.LedgerEntries.CountAsync(e => e.OrderId == order)); // earned, delivered, paid
        Assert.Equal(0, await db.LedgerLines.Where(l => l.Entry.OrderId == order).SumAsync(l => l.Amount));
        Assert.Equal(driverId, (await db.Payments.AsNoTracking().SingleAsync(p => p.OrderId == order)).CollectedBy);
    }

    [Fact]
    public async Task Replaying_an_action_changes_nothing_with_the_same_key_or_another()
    {
        var (_, driver, _, order) = await Ready();
        var stop = await fixture.StopAsync(order, "pickup");
        await Do(driver, order, "pickup", "start").Json();
        var key = Guid.NewGuid();
        var body = new { bagLetters = Two, code = TestOrders.PickupCode, occurredAt = Now() };

        await driver.Once($"/v1/driver/stops/{stop}/pickup", body, key).Json();
        await driver.Once($"/v1/driver/stops/{stop}/pickup", body, key).Json();
        await driver.Once($"/v1/driver/stops/{stop}/pickup", body).Json();

        await using var db = fixture.NewDb();
        Assert.Equal(1, await db.OrderEvents.CountAsync(e => e.OrderId == order && e.ToStatus == "picked_up"));
        Assert.Equal(2, await db.OrderBags.CountAsync(b => b.OrderId == order));
    }

    [Fact]
    public async Task A_wrong_code_is_refused_at_the_door_and_flagged_when_it_comes_late()
    {
        var (admin, driver, _, order) = await Ready();
        await Do(driver, order, "pickup", "start").Json();

        await Do(driver, order, "pickup", "pickup", new { bagLetters = Two, code = "9999", occurredAt = Now() })
            .Problem(HttpStatusCode.UnprocessableEntity, "code_wrong");
        Assert.Equal("pickup_en_route", await StateOf(order));

        // The same, typed twenty minutes ago without network, with a third bag.
        var late = await Do(driver, order, "pickup", "pickup",
            new { bagLetters = new[] { "A", "B", "C" }, code = "9999", occurredAt = Now().AddMinutes(-20) }).Json();

        Assert.Equal("done", Status(late));
        var seen = await admin.GetAsync($"/v1/admin/orders/{order}").Json();
        Assert.True(seen.GetProperty("onHold").GetBoolean());
        Assert.Equal(3, seen.GetProperty("bagLetters").GetArrayLength());
        Assert.Equal("code_mismatch", seen.GetProperty("issues")[0].GetProperty("type").GetString());

        // On hold, and still the bags go to the laundry.
        await Do(driver, order, "laundry_dropoff", "dropoff", new { bagLetters = new[] { "A", "B", "C" }, occurredAt = Now() }).Json();
        Assert.False((await admin.PutAtAsync(order, "at_laundry")).GetProperty("onHold").GetBoolean());
    }

    [Fact]
    public async Task Without_a_code_the_driver_says_why()
    {
        var (admin, driver, _, order) = await Ready();
        await Do(driver, order, "pickup", "start").Json();

        var both = await Do(driver, order, "pickup", "pickup", new { bagLetters = Two, code = "1234", codeMissingReason = "refused", occurredAt = Now() })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["code"], both.Fields());
        await Do(driver, order, "pickup", "pickup", new { bagLetters = new[] { "A", "C" }, codeMissingReason = "no_phone", occurredAt = Now() })
            .Problem(HttpStatusCode.UnprocessableEntity, "bags_mismatch");
        await Do(driver, order, "pickup", "pickup", new { bagLetters = Two, codeMissingReason = "no_phone", occurredAt = Now() }).Json();

        var seen = await admin.GetAsync($"/v1/admin/orders/{order}").Json();
        Assert.False(seen.GetProperty("onHold").GetBoolean());
        Assert.Equal(1, seen.GetProperty("issues").GetArrayLength());
    }

    [Fact]
    public async Task Nobody_answers_and_dispatch_sends_someone_again()
    {
        var (admin, driver, _, order) = await Ready();
        await Do(driver, order, "pickup", "start").Json();
        await Do(driver, order, "pickup", "arrive").Json();
        var file = (await driver.PostAsJsonAsync("/v1/files", new { purpose = "issue_photo", contentType = "image/jpeg", sizeBytes = 8 })
            .Json(HttpStatusCode.Created)).GetProperty("fileId").GetGuid();

        var failed = await Do(driver, order, "pickup", "fail",
            new { reason = "no_answer", note = "Deux appels", fileIds = new[] { file }, occurredAt = Now() }).Json();

        Assert.Equal("failed", Status(failed));
        Assert.Equal(0, failed.GetProperty("remaining").GetInt32()); // the drop-off is gone with it
        Assert.Equal("dispatched", await StateOf(order));
        var seen = await admin.GetAsync($"/v1/admin/orders/{order}").Json();
        Assert.Equal("customer_absent", seen.GetProperty("issues")[0].GetProperty("type").GetString());
        await driver.Once($"/v1/driver/orders/{order}/issues", new { type = "other", description = "x", fileIds = new[] { file } })
            .Problem(HttpStatusCode.BadRequest, "validation_failed"); // one photo, one problem

        var other = await fixture.NewDriverAsync();
        await admin.DispatchAsync(order, TestOrders.EnNour, other).Json();
        await using var db = fixture.NewDb();
        var again = await db.Stops.AsNoTracking().SingleAsync(s => s.OrderId == order && s.Type == "pickup" && s.Status == "pending");
        Assert.Equal((other, 2), (again.DriverId, again.Attempt));
    }

    [Fact]
    public async Task A_closed_laundry_leaves_the_bags_with_the_driver_and_dispatch_chooses_another()
    {
        var (admin, driver, driverId, order) = await Ready();
        await Do(driver, order, "pickup", "start").Json();
        await Do(driver, order, "pickup", "pickup", new { bagLetters = Two, code = TestOrders.PickupCode, occurredAt = Now() }).Json();
        Assert.DoesNotContain("dispatch", await Actions(admin, order));

        await Do(driver, order, "laundry_dropoff", "fail", new { reason = "laundry_closed", occurredAt = Now() }).Json();

        Assert.Equal("picked_up", await StateOf(order));
        Assert.Contains("dispatch", await Actions(admin, order));
        var sent = await admin.DispatchAsync(order, TestOrders.AlBaraka, driverId).Json();
        Assert.Equal("picked_up", sent.GetProperty("status").GetString());
        Assert.Equal("Al-Baraka", sent.GetProperty("laundry").GetProperty("name").GetString());
        await Do(driver, order, "laundry_dropoff", "dropoff", new { bagLetters = Two, occurredAt = Now() }).Json();
    }

    [Fact]
    public async Task A_delivery_that_failed_waits_at_the_office_and_goes_out_again()
    {
        var (admin, driver, driverId, order) = await Ready();
        await admin.PutAtAsync(order, "ready");
        await Do(driver, order, "laundry_collect", "collect", new { bagLetters = Two, code = TestOrders.LaundryCode, occurredAt = Now() }).Json();
        await Do(driver, order, "delivery", "start").Json();

        await Do(driver, order, "delivery", "fail", new { reason = "absent", occurredAt = Now() }).Json();
        Assert.Equal("ready", await StateOf(order));
        await admin.Once($"/v1/admin/orders/{order}/delivery", new { driverId, day = DateOnly.FromDateTime(DateTime.UtcNow) }).Json();

        await Do(driver, order, "delivery", "start").Json();
        Assert.Equal("out_for_delivery", await StateOf(order));
        await Do(driver, order, "delivery", "deliver", new { method = "bankily", amount = 638, occurredAt = Now() })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");
        var reference = Guid.NewGuid().ToString("N");
        var paid = await Do(driver, order, "delivery", "deliver", new { method = "bankily", amount = 638, reference, occurredAt = Now() }).Json();
        Assert.Equal(0, paid.GetProperty("cashOnHand").GetInt32());
        await using var db = fixture.NewDb();
        Assert.Equal("pending", (await db.Payments.AsNoTracking().SingleAsync(p => p.OrderId == order)).Status);
        Assert.Equal("pending", (await db.Orders.AsNoTracking().SingleAsync(o => o.Id == order)).PaymentStatus);

        // The same transfer cannot pay a second order.
        var second = await fixture.DispatchedAsync(admin, driverId);
        await admin.PutAtAsync(second, "ready");
        await Do(driver, second, "laundry_collect", "collect", new { bagLetters = Two, code = TestOrders.LaundryCode, occurredAt = Now() }).Json();
        await Do(driver, second, "delivery", "start").Json();
        await Do(driver, second, "delivery", "deliver", new { method = "bankily", amount = 638, reference, occurredAt = Now() })
            .Problem(HttpStatusCode.Conflict, "reference_used");
    }

    [Fact]
    public async Task Wrong_bags_hold_the_order()
    {
        var (admin, driver, _, order) = await Ready();
        await admin.PutAtAsync(order, "ready");

        await Do(driver, order, "laundry_collect", "fail", new { reason = "bag_mismatch", occurredAt = Now() }).Json();

        var seen = await admin.GetAsync($"/v1/admin/orders/{order}").Json();
        Assert.True(seen.GetProperty("onHold").GetBoolean());
        Assert.Equal("ready", seen.GetProperty("status").GetString());
        Assert.Equal("wrong_bag", seen.GetProperty("issues")[0].GetProperty("type").GetString());
    }

    [Fact]
    public async Task Off_duty_cancelled_and_other_drivers_are_refused()
    {
        var admin = await fixture.AdminAsync("owner");
        var driverId = await fixture.NewDriverAsync(onDuty: false);
        var driver = await fixture.DriverAsync(driverId);
        var order = await fixture.DispatchedAsync(admin, driverId);
        var stop = await fixture.StopAsync(order, "pickup");

        await Do(driver, order, "pickup", "start").Problem(HttpStatusCode.Conflict, "off_duty");
        await driver.PutAsJsonAsync("/v1/driver/duty", new { onDuty = true }).Json();
        await Do(driver, order, "pickup", "arrive").Problem(HttpStatusCode.Conflict, "invalid_transition");
        await Do(driver, order, "pickup", "dropoff", new { bagLetters = Two, occurredAt = Now() }).Problem(HttpStatusCode.Conflict, "invalid_transition");
        await driver.Once($"/v1/driver/stops/{stop}/start", new { }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        var stranger = await fixture.DriverAsync(ApiFixture.SidiBrahim);
        await stranger.Once($"/v1/driver/stops/{stop}/start", new { occurredAt = Now() }).Problem(HttpStatusCode.NotFound, "not_found");
        await stranger.Once($"/v1/driver/orders/{order}/issues", new { type = "other", description = "x" }).Problem(HttpStatusCode.NotFound, "not_found");

        await admin.PutAtAsync(order, "cancelled");
        await driver.Once($"/v1/driver/stops/{stop}/start", new { occurredAt = Now() }).Problem(HttpStatusCode.Conflict, "invalid_transition");
    }

    [Fact]
    public async Task A_driver_reports_a_problem_without_stopping()
    {
        var (admin, driver, _, order) = await Ready();

        var issue = await driver.Once($"/v1/driver/orders/{order}/issues", new { type = "stain", description = "Tache sur une melhfa", pieces = 1 })
            .Json(HttpStatusCode.Created);

        Assert.Equal("open", issue.GetProperty("status").GetString());
        Assert.True(issue.GetProperty("number").GetInt64() > 100);
        Assert.False((await admin.GetAsync($"/v1/admin/orders/{order}").Json()).GetProperty("onHold").GetBoolean());
        var wrong = await driver.Once($"/v1/driver/orders/{order}/issues", new { type = "code_mismatch", pieces = 0 })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["description", "pieces", "type"], wrong.Fields());
    }

    private static DateTimeOffset Now() => DateTimeOffset.UtcNow;

    private static string? Status(JsonElement result) => result.GetProperty("stop").GetProperty("status").GetString();

    private async Task<(HttpClient Admin, HttpClient Driver, Guid DriverId, Guid Order)> Ready()
    {
        var admin = await fixture.AdminAsync("owner");
        var driverId = await fixture.NewDriverAsync();
        return (admin, await fixture.DriverAsync(driverId), driverId, await fixture.DispatchedAsync(admin, driverId));
    }

    private async Task<HttpResponseMessage> Do(HttpClient driver, Guid order, string type, string action, object? body = null) =>
        await driver.Once($"/v1/driver/stops/{await fixture.StopAsync(order, type)}/{action}", body ?? new { occurredAt = Now() });

    private async Task<string> StateOf(Guid order)
    {
        await using var db = fixture.NewDb();
        return await db.Orders.Where(o => o.Id == order).Select(o => o.Status).SingleAsync();
    }

    private static async Task<List<string?>> Actions(HttpClient admin, Guid order) =>
        [.. (await admin.GetAsync($"/v1/admin/orders/{order}").Json()).GetProperty("actions").EnumerateArray().Select(a => a.GetString())];
}
