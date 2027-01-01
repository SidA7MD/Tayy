using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using NetTopologySuite.Geometries;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;

namespace Thiyabi.IntegrationTests;

public sealed class CreateOrderTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Path = "/v1/customer/orders";
    private static readonly Guid Teyarett = Guid.Parse("01970000-0000-7000-8000-000000000101");
    private static readonly Guid Ksar = Guid.Parse("01970000-0000-7000-8000-000000000103");
    private static readonly Guid Boubou = Guid.Parse("01970000-0000-7000-8000-000000000201");
    private static readonly Guid Melhfa = Guid.Parse("01970000-0000-7000-8000-000000000202");
    private static readonly Guid Other = Guid.Parse("01970000-0000-7000-8000-000000000203");
    private static int _next;

    private sealed record Person(string Token, Guid AddressId);

    [Fact]
    public async Task A_booking_takes_a_place_and_copies_the_address_and_the_prices()
    {
        var person = await NewPerson();
        var slot = await NewSlot();

        var response = await Book(person, slot, Example());

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var body = await response.Content.ReadAsStringAsync();
        var order = JsonDocument.Parse(body).RootElement;
        Assert.StartsWith("TY-", order.GetProperty("code").GetString(), StringComparison.Ordinal);
        Assert.Equal("placed", order.GetProperty("status").GetString());
        Assert.Equal("Maison", order.GetProperty("address").GetProperty("label").GetString());
        Assert.Equal(person.AddressId, order.GetProperty("address").GetProperty("id").GetGuid());
        Assert.Equal("Porte bleue", order.GetProperty("address").GetProperty("driverNote").GetString());
        Assert.Equal(slot, order.GetProperty("pickup").GetProperty("id").GetGuid());
        Assert.Matches("^[0-9]{4}$", order.GetProperty("pickupCode").GetString());
        Assert.Equal("estimate", order.GetProperty("price").GetProperty("kind").GetString());
        Assert.Equal(638, order.GetProperty("price").GetProperty("total").GetInt32());
        Assert.Equal(5, order.GetProperty("timeline").GetArrayLength());
        Assert.DoesNotContain("laundry", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("margin", body, StringComparison.OrdinalIgnoreCase);

        await using var db = fixture.NewDb();
        Assert.Equal(1, await Reserved(slot));
        var id = order.GetProperty("id").GetGuid();
        var line = await db.OrderEvents.AsNoTracking().SingleAsync(e => e.OrderId == id);
        Assert.Null(line.FromStatus);
        Assert.Equal("placed", line.ToStatus);
    }

    [Fact]
    public async Task The_same_request_sent_twice_books_once()
    {
        var person = await NewPerson();
        var slot = await NewSlot();
        var key = Guid.NewGuid();

        var first = await (await Book(person, slot, key: key)).Content.ReadFromJsonAsync<JsonElement>();
        var second = await (await Book(person, slot, key: key)).Content.ReadFromJsonAsync<JsonElement>();

        Assert.Equal(first.GetProperty("code").GetString(), second.GetProperty("code").GetString());
        Assert.Equal(1, await Reserved(slot));
    }

    [Fact]
    public async Task A_window_that_is_full_or_closed_refuses_the_booking()
    {
        var full = await NewSlot(capacity: 1);
        Assert.Equal(HttpStatusCode.Created, (await Book(await NewPerson(), full)).StatusCode);

        await AssertProblem(await Book(await NewPerson(), full), HttpStatusCode.Conflict, "slot_full");
        await AssertProblem(await Book(await NewPerson(), await NewSlot(closed: true)), HttpStatusCode.Conflict, "slot_closed");
        Assert.Equal(1, await Reserved(full));
    }

    [Fact]
    public async Task Six_bookings_at_once_leave_three_open_orders()
    {
        var person = await NewPerson();
        var slot = await NewSlot();

        var responses = await Task.WhenAll(Enumerable.Range(0, 6).Select(_ => Book(person, slot)));

        Assert.Equal(3, responses.Count(r => r.StatusCode == HttpStatusCode.Created));
        Assert.Equal(3, await Reserved(slot));
        await AssertProblem(responses.First(r => r.StatusCode != HttpStatusCode.Created), HttpStatusCode.Conflict, "too_many_open_orders");
    }

    [Fact]
    public async Task A_new_price_list_never_changes_an_old_order()
    {
        var person = await NewPerson();
        var placed = await (await Book(person, await NewSlot(), Example())).Content.ReadFromJsonAsync<JsonElement>();
        var next = Guid.CreateVersion7();
        await using var db = fixture.NewDb();
        db.PriceVersions.Add(new PriceVersion { Id = next, EffectiveFrom = DateTime.UtcNow.AddMinutes(-1), CreatedAt = DateTime.UtcNow });
        db.Prices.Add(new Price { PriceVersionId = next, CategoryId = Boubou, CustomerPrice = 99, LaundryPrice = 90 });
        await db.SaveChangesAsync();

        var read = await (await Get(person, placed.GetProperty("id").GetGuid())).Content.ReadFromJsonAsync<JsonElement>();

        await db.PriceVersions.Where(v => v.Id == next).ExecuteDeleteAsync();
        Assert.Equal(638, read.GetProperty("price").GetProperty("total").GetInt32());
    }

    [Fact]
    public async Task Without_a_count_there_is_no_price_yet()
    {
        var order = await (await Book(await NewPerson(), await NewSlot())).Content.ReadFromJsonAsync<JsonElement>();

        Assert.Equal(JsonValueKind.Null, order.GetProperty("price").ValueKind);
    }

    [Fact]
    public async Task A_closed_district_and_a_small_order_are_refused()
    {
        await AssertProblem(await Book(await NewPerson(Ksar), await NewSlot()), HttpStatusCode.UnprocessableEntity, "zone_closed");

        var person = await NewPerson();
        var slot = await NewSlot();
        await Set("minimumOrder", "700");
        var small = await Book(person, slot, Example());
        await Unset("minimumOrder");
        await AssertProblem(small, HttpStatusCode.UnprocessableEntity, "below_minimum");
        Assert.Equal(0, await Reserved(slot));
    }

    [Fact]
    public async Task Nobody_books_while_booking_is_closed()
    {
        var person = await NewPerson();
        var slot = await NewSlot();
        await Set("bookingOpen", "false");
        var response = await Book(person, slot);
        await Unset("bookingOpen");

        await AssertProblem(response, HttpStatusCode.ServiceUnavailable, "booking_closed");
    }

    [Fact]
    public async Task Wrong_fields_are_refused_with_their_names()
    {
        var person = await NewPerson();
        var stranger = await NewPerson();

        var response = await Post(person, new { addressId = stranger.AddressId, bags = 21, paymentMethod = "gold", estimate = new[] { new { quantity = 1 } } });

        var problem = await AssertProblem(response, HttpStatusCode.BadRequest, "validation_failed");
        var fields = problem.GetProperty("errors").EnumerateObject().Select(e => e.Name).Order(StringComparer.Ordinal);
        Assert.Equal(["addressId", "bags", "estimate", "paymentMethod", "slotId"], fields);
    }

    [Fact]
    public async Task Only_its_customer_can_read_an_order()
    {
        var owner = await NewPerson();
        var id = (await (await Book(owner, await NewSlot())).Content.ReadFromJsonAsync<JsonElement>()).GetProperty("id").GetGuid();

        Assert.Equal(HttpStatusCode.OK, (await Get(owner, id)).StatusCode);
        await AssertProblem(await Get(await NewPerson(), id), HttpStatusCode.NotFound, "not_found");
        await AssertProblem(await fixture.Api.CreateClient().GetAsync($"{Path}/{id}"), HttpStatusCode.Unauthorized, "unauthenticated");
    }

    // TY-2481: 4, 5 and 10 pieces, 638 MRU.
    private static object[] Example() =>
        [new { categoryId = Boubou, quantity = 4 }, new { categoryId = Melhfa, quantity = 5 }, new { categoryId = Other, quantity = 10 }];

    private Task<HttpResponseMessage> Book(Person person, Guid slotId, object[]? estimate = null, Guid? key = null) =>
        Post(person, new { slotId, addressId = person.AddressId, bags = 2, paymentMethod = "cash", estimate }, key);

    private Task<HttpResponseMessage> Post(Person person, object body, Guid? key = null)
    {
        var client = ClientOf(person);
        client.DefaultRequestHeaders.Add("Idempotency-Key", (key ?? Guid.NewGuid()).ToString());
        return client.PostAsJsonAsync(Path, body);
    }

    private Task<HttpResponseMessage> Get(Person person, Guid orderId) => ClientOf(person).GetAsync($"{Path}/{orderId}");

    private HttpClient ClientOf(Person person)
    {
        var client = fixture.Api.CreateClient();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", person.Token);
        return client;
    }

    private static async Task<JsonElement> AssertProblem(HttpResponseMessage response, HttpStatusCode status, string code)
    {
        Assert.Equal(status, response.StatusCode);
        var problem = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(code, problem.GetProperty("code").GetString());
        return problem;
    }

    private async Task<int> Reserved(Guid slotId)
    {
        await using var db = fixture.NewDb();
        return (await db.Slots.AsNoTracking().SingleAsync(s => s.Id == slotId)).Reserved;
    }

    private async Task Set(string key, string value)
    {
        await using var db = fixture.NewDb();
        db.AppSettings.Add(new AppSetting { Key = key, Value = value, UpdatedAt = DateTime.UtcNow });
        await db.SaveChangesAsync();
    }

    private async Task Unset(string key)
    {
        await using var db = fixture.NewDb();
        await db.AppSettings.Where(s => s.Key == key).ExecuteDeleteAsync();
    }

    /// <summary>A window tomorrow, at a minute no other window uses.</summary>
    private async Task<Guid> NewSlot(int capacity = 20, bool closed = false)
    {
        var day = DateOnly.FromDateTime(DateTime.UtcNow).AddDays(1);
        var startsAt = day.ToDateTime(new TimeOnly(5, Interlocked.Increment(ref _next) % 60, _next / 60), DateTimeKind.Utc);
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

    private async Task<Person> NewPerson(Guid? zoneId = null)
    {
        var id = Guid.CreateVersion7();
        var addressId = Guid.CreateVersion7();
        await using (var db = fixture.NewDb())
        {
            db.Users.Add(new User
            {
                Id = id,
                Kind = "customer",
                FullName = "Salka Mint Ahmed",
                Phone = $"+2224{Interlocked.Increment(ref _next):0000000}",
                Locale = "ar",
                Status = "active",
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow,
            });
            db.Addresses.Add(new Address
            {
                Id = addressId,
                CustomerId = id,
                Kind = "home",
                Label = "Maison",
                ZoneId = zoneId ?? Teyarett,
                Line = "Teyarett, îlot B",
                DriverNote = "Porte bleue",
                Location = new Point(-15.9558, 18.1265) { SRID = 4326 },
                IsDefault = true,
                CreatedAt = DateTime.UtcNow,
            });
            await db.SaveChangesAsync();
        }

        var (sessions, scope) = fixture.Resolve<Sessions>();
        using (scope)
        {
            var tokens = sessions.Start(id, Auth.Apps.Customer, new DeviceInfo("Itel", "android", "1.0.0"), ip: null);
            await scope.ServiceProvider.GetRequiredService<ThiyabiDb>().SaveChangesAsync();
            return new Person(tokens.AccessToken, addressId);
        }
    }
}
