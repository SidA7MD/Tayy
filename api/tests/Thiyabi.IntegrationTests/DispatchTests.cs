using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;

namespace Thiyabi.IntegrationTests;

/// <summary>getDispatchOptions, dispatchOrder and forceTransition, each on its own copy of a seeded order.</summary>
public sealed class DispatchTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Path = "/v1/admin/orders";
    private static readonly Guid EnNour = Guid.Parse("01970000-0000-7000-8000-000000000401");
    private static readonly Guid AlBaraka = Guid.Parse("01970000-0000-7000-8000-000000000402");
    private static readonly Guid Sidi = Guid.Parse("01970000-0000-7000-8000-000000000011");
    private static readonly Guid Moussa = Guid.Parse("01970000-0000-7000-8000-000000000012");
    private static readonly Guid Boubou = Guid.Parse("01970000-0000-7000-8000-000000000201");
    private static readonly Guid Melhfa = Guid.Parse("01970000-0000-7000-8000-000000000202");
    private static readonly Guid Other = Guid.Parse("01970000-0000-7000-8000-000000000203");

    [Fact]
    public async Task The_options_show_loads_and_stops_of_the_day()
    {
        var id = await NewOrder();

        var options = await (await fixture.AdminAsync("dispatcher")).GetAsync($"{Path}/{id}/dispatch-options").Json();

        Assert.Equal(19, options.GetProperty("piecesExpected").GetInt32());
        Assert.Equal(3, options.GetProperty("laundries").GetArrayLength());
        var driver = options.GetProperty("drivers").EnumerateArray().Single(d => d.GetProperty("id").GetGuid() == Sidi);
        Assert.True(driver.GetProperty("servesZone").GetBoolean());
        Assert.True(driver.GetProperty("onDuty").GetBoolean());
        await (await fixture.AdminAsync("support")).GetAsync($"{Path}/{id}/dispatch-options").Problem(HttpStatusCode.Forbidden, "forbidden");
        await (await fixture.AdminAsync("owner")).GetAsync($"{Path}/{Guid.NewGuid()}/dispatch-options").Problem(HttpStatusCode.NotFound, "not_found");
    }

    [Fact]
    public async Task Sending_an_order_gives_the_driver_two_stops_and_changing_the_driver_moves_them()
    {
        var admin = await fixture.AdminAsync("dispatcher");
        var id = await NewOrder();

        var sent = await Dispatch(admin, id, EnNour, Sidi).Json();
        var changed = await Dispatch(admin, id, AlBaraka, Moussa).Json();

        Assert.Equal("dispatched", sent.GetProperty("status").GetString());
        Assert.Equal("Sidi Brahim", sent.GetProperty("driver").GetString());
        Assert.Equal("En-Nour", sent.GetProperty("laundry").GetProperty("name").GetString());
        Assert.Equal("Moussa Ba", changed.GetProperty("driver").GetString());
        Assert.Equal("Al-Baraka", changed.GetProperty("laundry").GetProperty("name").GetString());
        await using var db = fixture.NewDb();
        var live = await db.Stops.AsNoTracking().Where(s => s.OrderId == id && s.Status == "pending").OrderBy(s => s.Position).ToListAsync();
        Assert.Equal(["pickup", "laundry_dropoff"], live.Select(s => s.Type));
        Assert.All(live, s => Assert.Equal(Moussa, s.DriverId));
        Assert.Equal(2, await db.OrderEvents.CountAsync(e => e.OrderId == id && e.ToStatus == "dispatched"));
    }

    [Fact]
    public async Task An_old_version_a_set_off_driver_and_unknown_people_are_refused()
    {
        var admin = await fixture.AdminAsync("owner");
        var id = await NewOrder();
        var old = await VersionOf(admin, id);
        await Dispatch(admin, id, EnNour, Sidi).Json();

        await Dispatch(admin, id, EnNour, Sidi, old).Problem(HttpStatusCode.PreconditionFailed, "version_conflict");
        var unknown = await Dispatch(admin, id, Guid.NewGuid(), Guid.NewGuid()).Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["driverId", "laundryId"], unknown.Fields());
        await Force(admin, id, new { to = "pickup_en_route", reason = "Téléphone éteint" }).Json();
        await Dispatch(admin, id, EnNour, Moussa).Problem(HttpStatusCode.Conflict, "invalid_transition");
        await Dispatch(await fixture.AdminAsync("support"), id, EnNour, Sidi, old).Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    [Fact]
    public async Task A_full_or_paused_laundry_and_a_blocked_driver_are_refused()
    {
        var admin = await fixture.AdminAsync("owner");
        var id = await NewOrder();
        await using var db = fixture.NewDb();
        var full = await NewLaundry(capacity: 18);
        var paused = await NewLaundry(capacity: 100, status: "paused");
        var blocked = Guid.CreateVersion7();
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            insert into users (id, kind, full_name, phone, status) values ({blocked}, 'driver', 'Bloqué', '+22236999999', 'blocked');
            insert into drivers (user_id, vehicle) values ({blocked}, 'Moto')
            """);

        await Dispatch(admin, id, full, Sidi).Problem(HttpStatusCode.Conflict, "laundry_over_capacity");
        await Dispatch(admin, id, paused, Sidi).Problem(HttpStatusCode.Conflict, "laundry_paused");
        await Dispatch(admin, id, EnNour, blocked).Problem(HttpStatusCode.Conflict, "driver_blocked");
        await Dispatch(admin, id, full, Sidi, acceptOverCapacity: true).Json();
    }

    [Fact]
    public async Task A_count_and_a_payment_can_be_entered_for_a_dead_phone()
    {
        var admin = await fixture.AdminAsync("dispatcher");
        var id = await NewOrder();
        await Dispatch(admin, id, EnNour, Sidi).Json();
        var noCount = await Force(admin, id, new { to = "washing", reason = "Panne" }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["items"], noCount.Fields());

        var washing = await Force(admin, id, new { to = "washing", reason = "Panne", items = Example() }).Json();

        Assert.Equal(638, washing.GetProperty("price").GetProperty("total").GetInt32());
        Assert.Equal("final", washing.GetProperty("price").GetProperty("kind").GetString());
        Assert.Equal(600, washing.GetProperty("laundryCost").GetInt32());
        Assert.Equal(38, washing.GetProperty("margin").GetInt32());
        Assert.Equal(["A", "B"], washing.GetProperty("bagLetters").EnumerateArray().Select(l => l.GetString()));

        var occurredAt = DateTimeOffset.UtcNow.AddMinutes(-5);
        var wrong = await Force(admin, id, new { to = "delivered", reason = "Panne", payment = new { method = "cash", amount = 600, occurredAt } })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["payment.amount"], wrong.Fields());
        var delivered = await Force(admin, id, new { to = "delivered", reason = "Panne", payment = new { method = "cash", amount = 638, occurredAt } }).Json();

        Assert.Equal("paid", delivered.GetProperty("paymentStatus").GetString());
        Assert.Equal(638, delivered.GetProperty("payments")[0].GetProperty("amount").GetInt32());
        Assert.Empty(delivered.GetProperty("actions").EnumerateArray());
        await Force(admin, id, new { to = "ready", reason = "Erreur" }).Problem(HttpStatusCode.Conflict, "invalid_transition");
        await using var db = fixture.NewDb();
        Assert.True(await db.Stops.Where(s => s.OrderId == id).AllAsync(s => s.Status == "done"));
        Assert.Equal(2, await db.AuditLogs.CountAsync(a => a.EntityId == id && a.Action == "order.corrected"));
    }

    [Fact]
    public async Task Going_back_forgets_the_count_and_the_stops_wait_again()
    {
        var admin = await fixture.AdminAsync("owner");
        var id = await NewOrder();
        await Dispatch(admin, id, EnNour, Sidi).Json();
        await Force(admin, id, new { to = "washing", reason = "Panne", items = Example() }).Json();

        var back = await Force(admin, id, new { to = "picked_up", reason = "Mauvaise commande" }).Json();

        Assert.Equal("estimate", back.GetProperty("price").GetProperty("kind").GetString());
        await using (var db = fixture.NewDb())
        {
            var stops = await db.Stops.AsNoTracking().Where(s => s.OrderId == id).ToDictionaryAsync(s => s.Type, s => s.Status);
            Assert.Equal("done", stops["pickup"]);
            Assert.Equal("pending", stops["laundry_dropoff"]);
        }

        var placed = await Force(admin, id, new { to = "placed", reason = "On recommence" }).Json();
        Assert.Equal(JsonValueKind.Null, placed.GetProperty("laundry").ValueKind);
        Assert.Equal(JsonValueKind.Null, placed.GetProperty("driver").ValueKind);
        await Dispatch(admin, id, AlBaraka, Moussa).Json();
    }

    [Fact]
    public async Task A_correction_needs_a_reason_a_laundry_another_state_and_the_right_role()
    {
        var admin = await fixture.AdminAsync("owner");
        var id = await NewOrder();

        var problem = await Force(admin, id, new { to = "lost" }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["reason", "to"], problem.Fields());
        await Force(admin, id, new { to = "placed", reason = "x" }).Problem(HttpStatusCode.Conflict, "invalid_transition");
        await Force(admin, id, new { to = "ready", reason = "x" }).Problem(HttpStatusCode.Conflict, "invalid_transition");
        await Force(admin, Guid.NewGuid(), new { to = "ready", reason = "x" }).Problem(HttpStatusCode.NotFound, "not_found");
        await Force(await fixture.AdminAsync("support"), id, new { to = "cancelled", reason = "x" }).Problem(HttpStatusCode.Forbidden, "forbidden");
        var cancelled = await Force(admin, id, new { to = "cancelled", reason = "Client parti" }).Json();
        Assert.Equal("cancelled", cancelled.GetProperty("status").GetString());
    }

    // TY-2481: 4, 5 and 10 pieces, 638 MRU.
    private static object[] Example() =>
        [new { categoryId = Boubou, quantity = 4 }, new { categoryId = Melhfa, quantity = 5 }, new { categoryId = Other, quantity = 10 }];

    [Fact]
    public async Task The_ledger_follows_a_correction_and_adds_up_to_zero()
    {
        var admin = await fixture.AdminAsync("owner");
        var driverId = await fixture.NewDriverAsync();
        var id = await fixture.DispatchedAsync(admin, driverId);

        await admin.PutAtAsync(id, "ready");
        Assert.Equal(-600, await Balance(id, $"payable:laundry:{EnNour}"));
        await admin.PutAtAsync(id, "washing"); // not ready after all
        Assert.Equal(0, await Balance(id, $"payable:laundry:{EnNour}"));
        await admin.PutAtAsync(id, "ready");
        await Force(admin, id, new { to = "delivered", reason = "Panne", payment = new { method = "cash", amount = 638, occurredAt = DateTimeOffset.UtcNow } }).Json();

        Assert.Equal(-600, await Balance(id, $"payable:laundry:{EnNour}"));
        Assert.Equal(600, await Balance(id, "laundry_cost"));
        Assert.Equal(-638, await Balance(id, "revenue"));
        Assert.Equal(0, await Balance(id, "receivable"));
        Assert.Equal(638, await Balance(id, $"cash:driver:{driverId}"));
        var list = await admin.GetAsync("/v1/admin/drivers").Json();
        Assert.Equal(638, list.EnumerateArray().Single(d => d.GetProperty("id").GetGuid() == driverId).GetProperty("cashOnHand").GetInt32());
    }

    private async Task<int> Balance(Guid orderId, string account)
    {
        await using var db = fixture.NewDb();
        return await db.LedgerLines.Where(l => l.Entry.OrderId == orderId && l.Account.Code == account).SumAsync(l => l.Amount);
    }

    private static async Task<HttpResponseMessage> Dispatch(
        HttpClient admin, Guid orderId, Guid laundryId, Guid driverId, string? version = null, bool acceptOverCapacity = false)
    {
        var request = new HttpRequestMessage(HttpMethod.Post, $"{Path}/{orderId}/dispatch")
        {
            Content = JsonContent.Create(new { laundryId, driverId, acceptOverCapacity }),
        };
        request.Headers.Add("Idempotency-Key", Guid.NewGuid().ToString());
        request.Headers.TryAddWithoutValidation("If-Match", version ?? await VersionOf(admin, orderId));
        return await admin.SendAsync(request);
    }

    private static Task<HttpResponseMessage> Force(HttpClient admin, Guid orderId, object body)
    {
        var request = new HttpRequestMessage(HttpMethod.Post, $"{Path}/{orderId}/transition") { Content = JsonContent.Create(body) };
        request.Headers.Add("Idempotency-Key", Guid.NewGuid().ToString());
        return admin.SendAsync(request);
    }

    private static async Task<string> VersionOf(HttpClient admin, Guid orderId) =>
        (await admin.GetAsync($"{Path}/{orderId}").Json()).GetProperty("version").GetString()!;

    private async Task<Guid> NewLaundry(int capacity, string status = "active")
    {
        var id = Guid.CreateVersion7();
        await using var db = fixture.NewDb();
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            insert into laundries (id, name_fr, name_ar, phone, address_line, location, daily_capacity_pieces, status)
            values ({id}, 'Test', 'تجربة', '+22245999999', 'Teyarett', 'SRID=4326;POINT(-15.95 18.12)'::geography, {capacity}, {status})
            """);
        return id;
    }

    /// <summary>Placed, two bags, an estimate of 19 pieces, in the window of TY-2482.</summary>
    private async Task<Guid> NewOrder()
    {
        var id = Guid.CreateVersion7();
        await using var db = fixture.NewDb();
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            insert into orders (id, customer_id, declared_bags, slot_id, pickup_from, pickup_to, laundry_due_at, return_due_at, contact_name,
                                contact_phone, zone_id, address_label, address_line, location, price_version_id, pickup_code, laundry_code)
            select {id}, customer_id, 2, slot_id, pickup_from, pickup_to, laundry_due_at, return_due_at, contact_name,
                   contact_phone, zone_id, address_label, address_line, location, price_version_id, '1234', '5678'
            from orders where code = 'TY-2482';
            insert into order_items (order_id, kind, category_id, quantity, customer_unit_price, laundry_unit_price) values
              ({id}, 'estimate', {Boubou}, 4, 52, 50), ({id}, 'estimate', {Melhfa}, 5, 22, 20), ({id}, 'estimate', {Other}, 10, 32, 30)
            """);
        return id;
    }
}
