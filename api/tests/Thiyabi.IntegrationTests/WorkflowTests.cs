using System.Net;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;

namespace Thiyabi.IntegrationTests;

/// <summary>An order never gets stuck in silence: the admin sees who must act, and has the button that lets it go on.</summary>
public sealed class WorkflowTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private static readonly string[] Two = ["A", "B"];

    [Fact]
    public async Task Nobody_answers_and_the_admin_is_told_that_the_order_has_no_driver()
    {
        var (admin, driver, driverId, order) = await Dispatched();
        Assert.Null(await Reason(admin, order));
        await Act(driver, order, "pickup", "start", new { occurredAt = Now() }).Json();

        await Act(driver, order, "pickup", "fail", new { reason = "no_answer", note = "Deux appels", occurredAt = Now() }).Json();

        var stuck = await Read(admin, order);
        Assert.Equal("no_driver", stuck.GetProperty("lateReason").GetString());
        var problem = Assert.Single(stuck.GetProperty("problems").EnumerateArray());
        Assert.Equal(("customer_absent", "no_answer", "Deux appels"), (Text(problem, "type"), Text(problem, "reason"), Text(problem, "note")));
        var late = (await admin.GetAsync("/v1/admin/orders?status=late&limit=100").Json()).GetProperty("items").EnumerateArray();
        Assert.Contains(late, o => o.GetProperty("id").GetGuid() == order && Text(o, "lateReason") == "no_driver");

        await admin.DispatchAsync(order, TestOrders.EnNour, driverId).Json();
        var again = await Read(admin, order);
        Assert.Equal(JsonValueKind.Null, again.GetProperty("lateReason").ValueKind);
        Assert.Empty(again.GetProperty("problems").EnumerateArray()); // sending it again settles it
    }

    [Fact]
    public async Task A_pickup_that_was_missed_is_seen_when_its_window_ends()
    {
        var (admin, _, _, order) = await Dispatched();
        await using var db = fixture.NewDb();
        await db.Database.ExecuteSqlInterpolatedAsync(
            $"update orders set pickup_from = now() - interval '3 hours', pickup_to = now() - interval '1 minute' where id = {order}");

        Assert.Equal("not_collected", await Reason(admin, order));
    }

    [Fact]
    public async Task An_order_on_hold_goes_on_once_the_problem_is_solved()
    {
        var (admin, _, _, order) = await Dispatched();
        await admin.PutAtAsync(order, "at_laundry");
        var laundry = await fixture.LaundryAsync(TestOrders.AtEnNour);
        await laundry.Once($"/v1/laundry/jobs/{order}/issues", new { type = "wrong_bag", description = "Un sac manque" }).Json(HttpStatusCode.Created);
        await laundry.Once($"/v1/laundry/jobs/{order}/count", new { items = TestOrders.Count() }).Problem(HttpStatusCode.Conflict, "invalid_transition");
        var held = await Read(admin, order);
        Assert.True(held.GetProperty("onHold").GetBoolean());
        Assert.Contains("release", held.GetProperty("actions").EnumerateArray().Select(a => a.GetString()));
        Assert.Equal("Un sac manque", Text(held.GetProperty("problems")[0], "note"));

        await (await fixture.AdminAsync("finance")).Once($"/v1/admin/orders/{order}/release", new { }).Problem(HttpStatusCode.Forbidden, "forbidden");
        var released = await admin.Once($"/v1/admin/orders/{order}/release", new { note = "Le sac était dans la moto" }).Json();

        Assert.False(released.GetProperty("onHold").GetBoolean());
        Assert.Empty(released.GetProperty("problems").EnumerateArray());
        Assert.DoesNotContain("release", released.GetProperty("actions").EnumerateArray().Select(a => a.GetString()));
        await laundry.Once($"/v1/laundry/jobs/{order}/count", new { items = TestOrders.Count() }).Json();
    }

    [Fact]
    public async Task A_laundry_that_is_ready_early_can_be_delivered_early()
    {
        var (admin, driver, _, order) = await Dispatched();
        await admin.PutAtAsync(order, "ready");
        await using (var db = fixture.NewDb())
        {
            var later = DateOnly.FromDateTime(DateTime.UtcNow).AddDays(2);
            await db.Stops.Where(s => s.OrderId == order && (s.Type == "laundry_collect" || s.Type == "delivery"))
                .ExecuteUpdateAsync(set => set.SetProperty(s => s.Day, later));
        }

        Assert.Single((await driver.GetAsync("/v1/driver/rounds").Json()).EnumerateArray());
        await Act(driver, order, "laundry_collect", "start", new { occurredAt = Now() }).Json();

        Assert.Empty((await driver.GetAsync("/v1/driver/rounds").Json()).EnumerateArray());
        var today = (await driver.GetAsync("/v1/driver/round").Json()).GetProperty("stops").EnumerateArray()
            .Where(s => s.GetProperty("status").GetString() != "done").Select(s => s.GetProperty("type").GetString());
        Assert.Equal(["laundry_collect", "delivery"], today);
        await Act(driver, order, "laundry_collect", "collect", new { bagLetters = Two, code = TestOrders.LaundryCode, occurredAt = Now() }).Json();
        await Act(driver, order, "delivery", "start", new { occurredAt = Now() }).Json();
    }

    [Fact]
    public async Task A_customer_who_agrees_is_collected_before_the_day()
    {
        var (_, driver, _, order) = await Dispatched();
        await using (var db = fixture.NewDb())
        {
            var later = DateOnly.FromDateTime(DateTime.UtcNow).AddDays(1);
            await db.Stops.Where(s => s.OrderId == order).ExecuteUpdateAsync(set => set.SetProperty(s => s.Day, later));
        }

        Assert.Empty((await driver.GetAsync("/v1/driver/round").Json()).GetProperty("stops").EnumerateArray());
        await Act(driver, order, "pickup", "start", new { occurredAt = Now() }).Json();

        Assert.Empty((await driver.GetAsync("/v1/driver/rounds").Json()).EnumerateArray());
        var today = (await driver.GetAsync("/v1/driver/round").Json()).GetProperty("stops").EnumerateArray();
        Assert.Equal(["pickup", "laundry_dropoff"], today.Select(s => s.GetProperty("type").GetString()));
    }

    private async Task<(HttpClient Admin, HttpClient Driver, Guid DriverId, Guid Order)> Dispatched()
    {
        var admin = await fixture.AdminAsync("owner");
        var driverId = await fixture.NewDriverAsync();
        var order = await fixture.DispatchedAsync(admin, driverId);
        // Whatever the hour of the test, nothing is late by itself.
        await using var db = fixture.NewDb();
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            update orders set pickup_from = now() + interval '2 hours', pickup_to = now() + interval '4 hours',
                              laundry_due_at = now() + interval '1 day', return_due_at = now() + interval '2 days' where id = {order}
            """);
        return (admin, await fixture.DriverAsync(driverId), driverId, order);
    }

    private async Task<HttpResponseMessage> Act(HttpClient driver, Guid order, string type, string action, object body) =>
        await driver.Once($"/v1/driver/stops/{await fixture.StopAsync(order, type)}/{action}", body);

    private static Task<JsonElement> Read(HttpClient admin, Guid order) => admin.GetAsync($"/v1/admin/orders/{order}").Json();

    private static async Task<string?> Reason(HttpClient admin, Guid order) => (await Read(admin, order)).GetProperty("lateReason").GetString();

    private static string? Text(JsonElement from, string name) => from.GetProperty(name).GetString();

    private static DateTimeOffset Now() => DateTimeOffset.UtcNow;
}
