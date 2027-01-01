using System.Text.Json;
using Microsoft.EntityFrameworkCore;

namespace Thiyabi.IntegrationTests;

/// <summary>A test's own order, so tests do not disturb each other: two bags, 19 pieces, 638 MRU as TY-2481.</summary>
internal static class TestOrders
{
    public static readonly Guid EnNour = Guid.Parse("01970000-0000-7000-8000-000000000401");
    public static readonly Guid AlBaraka = Guid.Parse("01970000-0000-7000-8000-000000000402");

    /// <summary>The people who sign in there.</summary>
    public static readonly Guid AtEnNour = Guid.Parse("01970000-0000-7000-8000-000000000021");
    public static readonly Guid AtAlBaraka = Guid.Parse("01970000-0000-7000-8000-000000000022");
    public const string PickupCode = "1234";
    public const string LaundryCode = "5678";

    private static readonly Guid Boubou = Guid.Parse("01970000-0000-7000-8000-000000000201");
    private static readonly Guid Melhfa = Guid.Parse("01970000-0000-7000-8000-000000000202");
    private static readonly Guid Other = Guid.Parse("01970000-0000-7000-8000-000000000203");

    public static object[] Count() =>
        [new { categoryId = Boubou, quantity = 4 }, new { categoryId = Melhfa, quantity = 5 }, new { categoryId = Other, quantity = 10 }];

    /// <summary>A driver on duty with an empty round.</summary>
    public static async Task<Guid> NewDriverAsync(this ApiFixture fixture, bool onDuty = true)
    {
        var id = Guid.CreateVersion7();
        var phone = $"+2224{Random.Shared.Next(1_000_000, 9_999_999)}";
        await using var db = fixture.NewDb();
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            insert into users (id, kind, full_name, phone) values ({id}, 'driver', 'Driver of a test', {phone});
            insert into drivers (user_id, vehicle, on_duty) values ({id}, 'Moto', {onDuty})
            """);
        return id;
    }

    public static async Task<Guid> NewOrderAsync(this ApiFixture fixture)
    {
        var id = Guid.CreateVersion7();
        await using var db = fixture.NewDb();
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            insert into orders (id, customer_id, declared_bags, slot_id, pickup_from, pickup_to, laundry_due_at, return_due_at, contact_name,
                                contact_phone, zone_id, address_label, address_line, driver_note, location, price_version_id, pickup_code, laundry_code)
            select {id}, customer_id, 2, slot_id, pickup_from, pickup_to, laundry_due_at, return_due_at, contact_name,
                   contact_phone, zone_id, address_label, address_line, 'Porte bleue', location, price_version_id, {PickupCode}, {LaundryCode}
            from orders where code = 'TY-2482';
            insert into order_items (order_id, kind, category_id, quantity, customer_unit_price, laundry_unit_price) values
              ({id}, 'estimate', {Boubou}, 4, 52, 50), ({id}, 'estimate', {Melhfa}, 5, 22, 20), ({id}, 'estimate', {Other}, 10, 32, 30)
            """);
        return id;
    }

    /// <summary>An order that dispatch sent to En-Nour with this driver.</summary>
    public static async Task<Guid> DispatchedAsync(this ApiFixture fixture, HttpClient admin, Guid driverId)
    {
        var id = await fixture.NewOrderAsync();
        await admin.DispatchAsync(id, EnNour, driverId).Json();
        return id;
    }

    public static async Task<HttpResponseMessage> DispatchAsync(this HttpClient admin, Guid orderId, Guid laundryId, Guid driverId)
    {
        var version = (await admin.GetAsync($"/v1/admin/orders/{orderId}").Json()).GetProperty("version").GetString()!;
        var request = new HttpRequestMessage(HttpMethod.Post, $"/v1/admin/orders/{orderId}/dispatch")
        {
            Content = System.Net.Http.Json.JsonContent.Create(new { laundryId, driverId, acceptOverCapacity = true }),
        };
        request.Headers.Add("Idempotency-Key", Guid.NewGuid().ToString());
        request.Headers.TryAddWithoutValidation("If-Match", version);
        return await admin.SendAsync(request);
    }

    /// <summary>A correction by hand, when a test is not about the laundry app.</summary>
    public static Task<JsonElement> PutAtAsync(this HttpClient admin, Guid orderId, string status) =>
        admin.Once($"/v1/admin/orders/{orderId}/transition", new { to = status, reason = "Test", items = status is "washing" or "ready" ? Count() : null })
            .Json();

    /// <summary>The live stop of this kind.</summary>
    public static async Task<Guid> StopAsync(this ApiFixture fixture, Guid orderId, string type)
    {
        await using var db = fixture.NewDb();
        return await db.Stops.Where(s => s.OrderId == orderId && s.Type == type && s.Status != "failed" && s.Status != "cancelled")
            .Select(s => s.Id).SingleAsync();
    }
}
