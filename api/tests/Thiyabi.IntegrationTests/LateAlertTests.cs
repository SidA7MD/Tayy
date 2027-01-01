using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Modules.Orders;

namespace Thiyabi.IntegrationTests;

/// <summary>You are told when bags are not received within 15 minutes or not ready on time.</summary>
public sealed class LateAlertTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    [Fact]
    public async Task Bags_that_nobody_received_open_one_problem_that_closes_by_itself()
    {
        var admin = await fixture.AdminAsync("owner");
        var driverId = await fixture.NewDriverAsync();
        var driver = await fixture.DriverAsync(driverId);
        var order = await fixture.DispatchedAsync(admin, driverId);
        await admin.PutAtAsync(order, "picked_up");
        var left = new { bagLetters = new[] { "A", "B" }, occurredAt = DateTimeOffset.UtcNow };
        await driver.Once($"/v1/driver/stops/{await fixture.StopAsync(order, "laundry_dropoff")}/dropoff", left).Json();
        await using var db = fixture.NewDb();
        await LateAlerts.CheckAsync(db, DateTimeOffset.UtcNow, CancellationToken.None);
        Assert.Empty(await Open(order, "not_received"));
        await db.Database.ExecuteSqlInterpolatedAsync(
            $"update stops set finished_at = now() - interval '16 minutes' where order_id = {order} and type = 'laundry_dropoff'");

        await LateAlerts.CheckAsync(db, DateTimeOffset.UtcNow, CancellationToken.None);
        await LateAlerts.CheckAsync(db, DateTimeOffset.UtcNow, CancellationToken.None);

        Assert.Single(await Open(order, "not_received"));
        var row = (await admin.GetAsync("/v1/admin/orders?status=late&limit=100").Json()).GetProperty("items").EnumerateArray();
        Assert.Contains(row, o => o.GetProperty("id").GetGuid() == order);

        await (await fixture.LaundryAsync(TestOrders.AtEnNour)).Once($"/v1/laundry/jobs/{order}/receive", new { bagLetters = new[] { "A", "B" } }).Json();
        await LateAlerts.CheckAsync(db, DateTimeOffset.UtcNow, CancellationToken.None);
        Assert.Empty(await Open(order, "not_received"));
    }

    [Fact]
    public async Task A_laundry_that_is_not_ready_on_time_is_noticed()
    {
        var admin = await fixture.AdminAsync("owner");
        var order = await fixture.DispatchedAsync(admin, await fixture.NewDriverAsync());
        await admin.PutAtAsync(order, "washing");
        await using var db = fixture.NewDb();
        var due = (await db.Orders.AsNoTracking().SingleAsync(o => o.Id == order)).LaundryDueAt;

        await LateAlerts.CheckAsync(db, new DateTimeOffset(due).AddMinutes(1), CancellationToken.None);

        Assert.Single(await Open(order, "not_ready"));
    }

    private async Task<List<Guid>> Open(Guid order, string reason)
    {
        await using var db = fixture.NewDb();
        return await db.Issues.Where(i => i.OrderId == order && i.Type == "late" && i.Description == reason && i.Status == "open")
            .Select(i => i.Id).ToListAsync();
    }
}
