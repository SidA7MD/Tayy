using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database.Entities;

namespace Thiyabi.IntegrationTests;

/// <summary>changeOrder, updateAdminOrder and createAdminOrder.</summary>
public sealed class OrderChangeTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Admin = "/v1/admin/orders";
    private const string Customer = "/v1/customer/orders";
    private static readonly Guid Teyarett = Guid.Parse("01970000-0000-7000-8000-000000000101");
    private static readonly Guid Ksar = Guid.Parse("01970000-0000-7000-8000-000000000103");
    private static readonly Guid Boubou = Guid.Parse("01970000-0000-7000-8000-000000000201");
    private static int _next;

    [Fact]
    public async Task A_phone_order_creates_the_customer_and_keeps_the_address()
    {
        var support = await fixture.AdminAsync("support");
        var slot = await NewSlot();
        var phone = NewPhone();

        var order = await Take(support, phone, slot).Json(HttpStatusCode.Created);
        await Take(support, phone, slot, name: "Vatma").Json(HttpStatusCode.Created);

        Assert.Equal("phone", order.GetProperty("source").GetString());
        Assert.Equal("placed", order.GetProperty("status").GetString());
        Assert.Equal(phone, order.GetProperty("customer").GetProperty("phone").GetString());
        Assert.Equal(104, order.GetProperty("price").GetProperty("total").GetInt32());
        Assert.Equal(4, order.GetProperty("margin").GetInt32());
        Assert.Equal(["edit", "cancel"], order.GetProperty("actions").EnumerateArray().Select(a => a.GetString()));
        Assert.Matches("^[0-9]{4}$", order.GetProperty("pickupCode").GetString()); // read aloud to the caller
        Assert.Equal(2, await Reserved(slot));
        await using var db = fixture.NewDb();
        var customer = await db.Users.AsNoTracking().SingleAsync(u => u.Kind == "customer" && u.Phone == phone);
        Assert.Equal("Salka", customer.FullName);
        Assert.Equal(1, await db.Addresses.CountAsync(a => a.CustomerId == customer.Id && a.IsDefault));
        Assert.Equal(1, await db.Addresses.CountAsync(a => a.CustomerId == customer.Id));
        Assert.False(await db.CustomerProfiles.AnyAsync(p => p.UserId == customer.Id)); // nobody accepts the terms for them
    }

    [Fact]
    public async Task The_same_phone_order_sent_twice_books_once()
    {
        var support = await fixture.AdminAsync("support");
        var slot = await NewSlot();
        var phone = NewPhone();
        var key = Guid.NewGuid();

        var first = await Take(support, phone, slot, key: key).Json(HttpStatusCode.Created);
        var second = await Take(support, phone, slot, key: key).Json(HttpStatusCode.Created);

        Assert.Equal(first.GetProperty("code").GetString(), second.GetProperty("code").GetString());
        Assert.Equal(1, await Reserved(slot));
    }

    [Fact]
    public async Task A_phone_order_that_cannot_be_served_is_refused_and_leaves_no_customer()
    {
        var support = await fixture.AdminAsync("support");
        var phone = NewPhone();
        var full = await NewSlot(capacity: 1);
        await Take(support, NewPhone(), full).Json(HttpStatusCode.Created);

        await Take(support, phone, full).Problem(HttpStatusCode.Conflict, "slot_full");
        await Take(support, phone, await NewSlot(), zoneId: Ksar).Problem(HttpStatusCode.UnprocessableEntity, "zone_closed");
        var closed = await Take(support, phone, await NewSlot(closed: true)).Problem(HttpStatusCode.BadRequest, "validation_failed");
        var outside = await Take(support, phone, await NewSlot(), lat: 18.2).Problem(HttpStatusCode.BadRequest, "validation_failed");
        await Take(await fixture.AdminAsync("finance"), phone, await NewSlot()).Problem(HttpStatusCode.Forbidden, "forbidden");

        Assert.Equal(["slotId"], closed.Fields());
        Assert.Equal(["address.location"], outside.Fields());
        await using var db = fixture.NewDb();
        Assert.False(await db.Users.AnyAsync(u => u.Phone == phone));
    }

    [Fact]
    public async Task Wrong_fields_of_a_phone_order_are_named()
    {
        var problem = await Send(await fixture.AdminAsync("owner"), HttpMethod.Post, Admin, new { customerPhone = "45", bags = 0, address = new { kind = "home" } })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");

        Assert.Equal(
            ["address.label", "address.line", "address.location", "address.zoneId", "bags", "customerName", "customerPhone", "paymentMethod", "slotId"],
            problem.Fields());
    }

    [Fact]
    public async Task A_blocked_customer_gets_no_phone_order()
    {
        var support = await fixture.AdminAsync("support");
        var phone = NewPhone();
        await Take(support, phone, await NewSlot()).Json(HttpStatusCode.Created);
        await using var db = fixture.NewDb();
        await db.Users.Where(u => u.Phone == phone).ExecuteUpdateAsync(set => set.SetProperty(u => u.Status, "blocked"));

        var problem = await Take(support, phone, await NewSlot()).Problem(HttpStatusCode.BadRequest, "validation_failed");

        Assert.Equal(["customerPhone"], problem.Fields());
    }

    [Fact]
    public async Task The_customer_moves_the_pickup_and_the_old_place_is_free()
    {
        var (customer, id, before) = await NewOrder();
        var after = await NewSlot();

        var changed = await Send(customer, HttpMethod.Patch, $"{Customer}/{id}", new { slotId = after, paymentMethod = "bankily" }).Json();

        Assert.Equal(after, changed.GetProperty("pickup").GetProperty("id").GetGuid());
        Assert.Equal("Porte bleue", changed.GetProperty("address").GetProperty("driverNote").GetString()); // not sent, not touched
        Assert.Equal(0, await Reserved(before));
        Assert.Equal(1, await Reserved(after));
        await using var db = fixture.NewDb();
        var line = await db.OrderEvents.AsNoTracking().SingleAsync(e => e.OrderId == id && e.Type == "changed");
        Assert.Null(line.ToStatus);
        Assert.Equal("bankily", (await db.Orders.AsNoTracking().SingleAsync(o => o.Id == id)).PaymentMethod);
    }

    [Fact]
    public async Task A_note_sent_as_null_is_removed()
    {
        var (customer, id, _) = await NewOrder();

        var changed = await Send(customer, HttpMethod.Patch, $"{Customer}/{id}", new { driverNote = (string?)null }).Json();

        Assert.Equal(JsonValueKind.Null, changed.GetProperty("address").GetProperty("driverNote").ValueKind);
    }

    [Fact]
    public async Task A_full_or_closed_window_changes_nothing()
    {
        var (customer, id, before) = await NewOrder();
        var full = await NewSlot(capacity: 1);
        await Take(await fixture.AdminAsync("support"), NewPhone(), full).Json(HttpStatusCode.Created);

        await Send(customer, HttpMethod.Patch, $"{Customer}/{id}", new { slotId = full }).Problem(HttpStatusCode.Conflict, "slot_full");
        await Send(customer, HttpMethod.Patch, $"{Customer}/{id}", new { slotId = await NewSlot(closed: true) }).Problem(HttpStatusCode.Conflict, "slot_closed");

        Assert.Equal(1, await Reserved(before));
        Assert.Equal(1, await Reserved(full));
    }

    [Fact]
    public async Task Once_the_driver_sets_off_nothing_changes_and_strangers_never_can()
    {
        var (customer, id, _) = await NewOrder();
        var (stranger, _, _) = await NewOrder();
        var body = new { paymentMethod = "bankily" };

        await Send(stranger, HttpMethod.Patch, $"{Customer}/{id}", body).Problem(HttpStatusCode.NotFound, "not_found");
        await Send(customer, HttpMethod.Patch, $"{Customer}/{id}", new { addressId = Guid.NewGuid() }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        await SetLate(id);
        await Send(customer, HttpMethod.Patch, $"{Customer}/{id}", body).Problem(HttpStatusCode.Conflict, "order_locked");
        var admin = await fixture.AdminAsync("owner");
        await Change(admin, id, await VersionOf(admin, id), body).Problem(HttpStatusCode.Conflict, "order_locked");
    }

    [Fact]
    public async Task Two_admins_at_once_the_second_reads_again()
    {
        var (_, id, _) = await NewOrder();
        var admin = await fixture.AdminAsync("support");
        var version = await VersionOf(admin, id);

        var changed = await Change(admin, id, version, new { driverNote = "Sonner deux fois" }).Json();

        Assert.NotEqual(version, changed.GetProperty("version").GetString());
        Assert.Equal("Sonner deux fois", changed.GetProperty("address").GetProperty("driverNote").GetString());
        await Change(admin, id, version, new { paymentMethod = "bankily" }).Problem(HttpStatusCode.PreconditionFailed, "version_conflict");
        await Change(admin, id, null, new { paymentMethod = "bankily" }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        await Change(admin, Guid.NewGuid(), version, new { paymentMethod = "bankily" }).Problem(HttpStatusCode.NotFound, "not_found");
        await Change(await fixture.AdminAsync("finance"), id, version, new { paymentMethod = "bankily" }).Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    [Fact]
    public async Task When_a_sent_order_moves_the_drivers_stops_follow()
    {
        await using var db = fixture.NewDb();
        var order = await db.Orders.AsNoTracking().SingleAsync(o => o.Code == "TY-2479");
        var slotId = await NewSlot();
        var slot = await db.Slots.AsNoTracking().SingleAsync(s => s.Id == slotId);
        var admin = await fixture.AdminAsync("owner");

        await Change(admin, order.Id, await VersionOf(admin, order.Id), new { slotId }).Json();

        var stop = await db.Stops.AsNoTracking().SingleAsync(s => s.OrderId == order.Id && s.Type == "pickup");
        Assert.Equal(slot.Day, stop.Day);
        Assert.Equal(slot.StartsAt, stop.WindowFrom);
        Assert.Equal(slot.EndsAt, stop.WindowTo);
    }

    /// <summary>An order taken by phone, and the client of its customer.</summary>
    private async Task<(HttpClient Customer, Guid OrderId, Guid SlotId)> NewOrder()
    {
        var slot = await NewSlot();
        var phone = NewPhone();
        var order = await Take(await fixture.AdminAsync("support"), phone, slot).Json(HttpStatusCode.Created);
        await using var db = fixture.NewDb();
        var customerId = (await db.Users.AsNoTracking().SingleAsync(u => u.Kind == "customer" && u.Phone == phone)).Id;
        return (await fixture.CustomerAsync(customerId), order.GetProperty("id").GetGuid(), slot);
    }

    private static Task<HttpResponseMessage> Take(
        HttpClient admin, string phone, Guid slotId, string name = "Salka", Guid? zoneId = null, double lat = 18.1265, Guid? key = null) =>
        Send(admin, HttpMethod.Post, Admin, new
        {
            customerName = name,
            customerPhone = phone,
            address = new
            {
                kind = "home",
                label = "Maison",
                zoneId = zoneId ?? Teyarett,
                line = "Teyarett, îlot C",
                driverNote = "Porte bleue",
                location = new { lat, lng = -15.9558 },
            },
            slotId,
            bags = 1,
            estimate = new[] { new { categoryId = Boubou, quantity = 2 } },
            paymentMethod = "cash",
        }, key: key);

    private static Task<HttpResponseMessage> Change(HttpClient admin, Guid orderId, string? version, object body) =>
        Send(admin, HttpMethod.Patch, $"{Admin}/{orderId}", body, version);

    private static Task<HttpResponseMessage> Send(HttpClient client, HttpMethod method, string path, object body, string? version = null, Guid? key = null)
    {
        var request = new HttpRequestMessage(method, path) { Content = JsonContent.Create(body) };
        if (method == HttpMethod.Post) request.Headers.Add("Idempotency-Key", (key ?? Guid.NewGuid()).ToString());
        if (version is not null) request.Headers.TryAddWithoutValidation("If-Match", version);
        return client.SendAsync(request);
    }

    private static async Task<string> VersionOf(HttpClient admin, Guid orderId) =>
        (await admin.GetAsync($"{Admin}/{orderId}").Json()).GetProperty("version").GetString()!;

    private static string NewPhone() => $"+2223{Interlocked.Increment(ref _next):D7}";

    private async Task SetLate(Guid orderId)
    {
        await using var db = fixture.NewDb();
        var laundryId = await db.Laundries.Select(l => l.Id).FirstAsync();
        await db.Orders.Where(o => o.Id == orderId)
            .ExecuteUpdateAsync(set => set.SetProperty(o => o.Status, "pickup_en_route").SetProperty(o => o.LaundryId, laundryId));
    }

    private async Task<int> Reserved(Guid slotId)
    {
        await using var db = fixture.NewDb();
        return (await db.Slots.AsNoTracking().SingleAsync(s => s.Id == slotId)).Reserved;
    }

    /// <summary>A window in three days, at a minute no other window uses.</summary>
    private async Task<Guid> NewSlot(int capacity = 20, bool closed = false)
    {
        var day = DateOnly.FromDateTime(DateTime.UtcNow).AddDays(3);
        var startsAt = day.ToDateTime(new TimeOnly(3, 0), DateTimeKind.Utc).AddMinutes(Interlocked.Increment(ref _next));
        var slot = new Slot
        {
            Id = Guid.CreateVersion7(),
            Day = day,
            StartsAt = startsAt,
            EndsAt = startsAt.AddHours(2),
            BookableUntil = startsAt,
            ReturnDueAt = startsAt.AddDays(1),
            LaundryDueAt = startsAt.AddDays(1),
            Capacity = capacity,
            IsClosed = closed,
        };
        await using var db = fixture.NewDb();
        db.Slots.Add(slot);
        await db.SaveChangesAsync();
        return slot.Id;
    }
}
