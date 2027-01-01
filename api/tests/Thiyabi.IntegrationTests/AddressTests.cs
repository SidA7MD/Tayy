using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;

namespace Thiyabi.IntegrationTests;

public sealed class AddressTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Path = "/v1/customer/addresses";
    private static readonly Guid Teyarett = Guid.Parse("01970000-0000-7000-8000-000000000101"); // open, with an outline
    private static readonly Guid Ksar = Guid.Parse("01970000-0000-7000-8000-000000000103");     // closed
    private static int _next;

    [Fact]
    public async Task The_first_address_is_the_default_and_comes_back_as_sent()
    {
        var customer = await NewCustomer();

        var response = await Send(customer, HttpMethod.Post, Path, Input(label: "  المنزل  "));

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var address = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal("المنزل", address.GetProperty("label").GetString());
        Assert.Equal("teyarett", address.GetProperty("zone").GetProperty("code").GetString());
        Assert.Equal(18.1265, address.GetProperty("location").GetProperty("lat").GetDouble(), 6);
        Assert.Equal(-15.9558, address.GetProperty("location").GetProperty("lng").GetDouble(), 6);
        Assert.Equal(JsonValueKind.Null, address.GetProperty("driverNote").ValueKind);
        Assert.True(address.GetProperty("isDefault").GetBoolean());
        Assert.Single(await List(customer));
    }

    [Fact]
    public async Task A_pin_outside_the_district_is_refused()
    {
        var customer = await NewCustomer();

        await AssertProblem(await Send(customer, HttpMethod.Post, Path, Input(lat: 18.2)),
            HttpStatusCode.UnprocessableEntity, "location_outside_zone");

        var id = await Add(customer);
        await AssertProblem(await Send(customer, HttpMethod.Patch, $"{Path}/{id}", Input(lng: -15.9)),
            HttpStatusCode.UnprocessableEntity, "location_outside_zone");
    }

    [Fact]
    public async Task A_closed_district_is_refused_even_inside_its_outline()
    {
        var closed = Guid.CreateVersion7();
        await using (var db = fixture.NewDb())
        {
            await db.Database.ExecuteSqlInterpolatedAsync($"""
                insert into zones (id, code, name_ar, name_fr, area, is_open)
                select {closed}, {"closed-" + closed}, 'مغلقة', 'Fermée', area, false from zones where id = {Teyarett}
                """);
        }

        var customer = await NewCustomer();
        await AssertProblem(await Send(customer, HttpMethod.Post, Path, Input(zoneId: closed)),
            HttpStatusCode.UnprocessableEntity, "location_outside_zone");
        await AssertProblem(await Send(customer, HttpMethod.Post, Path, Input(zoneId: Ksar)),
            HttpStatusCode.UnprocessableEntity, "location_outside_zone");
    }

    [Fact]
    public async Task Wrong_fields_are_refused_with_their_names()
    {
        var customer = await NewCustomer();

        var response = await Send(customer, HttpMethod.Post, Path, new
        {
            kind = "castle",
            label = " ",
            zoneId = Guid.NewGuid(),
            driverNote = new string('x', 201),
            location = new { lat = 18.1 },
        });

        var problem = await AssertProblem(response, HttpStatusCode.BadRequest, "validation_failed");
        var fields = problem.GetProperty("errors").EnumerateObject().Select(e => e.Name).Order(StringComparer.Ordinal);
        Assert.Equal(["driverNote", "kind", "label", "line", "location", "zoneId"], fields);
    }

    [Fact]
    public async Task Choosing_another_default_moves_it()
    {
        var customer = await NewCustomer();
        var first = await Add(customer);
        var second = await Add(customer);
        Assert.Equal(first, Default(await List(customer)));

        var response = await Send(customer, HttpMethod.Patch, $"{Path}/{second}", Input(isDefault: true));

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(second, Default(await List(customer)));

        // Turning the default off without naming another one leaves it where it is.
        await Send(customer, HttpMethod.Patch, $"{Path}/{second}", Input(isDefault: false));
        Assert.Equal(second, Default(await List(customer)));
    }

    [Fact]
    public async Task Ten_addresses_at_once_leave_one_default()
    {
        var customer = await NewCustomer();

        var responses = await Task.WhenAll(Enumerable.Range(0, 10).Select(_ => Send(customer, HttpMethod.Post, Path, Input(isDefault: true))));

        Assert.All(responses, response => Assert.Equal(HttpStatusCode.Created, response.StatusCode));
        var addresses = await List(customer);
        Assert.Equal(10, addresses.Count);
        Default(addresses);
    }

    [Fact]
    public async Task Removing_the_default_passes_it_on()
    {
        var customer = await NewCustomer();
        var first = await Add(customer);
        var second = await Add(customer);

        Assert.Equal(HttpStatusCode.NoContent, (await Send(customer, HttpMethod.Delete, $"{Path}/{first}")).StatusCode);

        Assert.Equal(second, Default(await List(customer)));
        await AssertProblem(await Send(customer, HttpMethod.Delete, $"{Path}/{first}"), HttpStatusCode.NotFound, "not_found");
    }

    [Fact]
    public async Task Someone_elses_address_does_not_exist()
    {
        var id = await Add(await NewCustomer());
        var stranger = await NewCustomer();

        Assert.Empty(await List(stranger));
        await AssertProblem(await Send(stranger, HttpMethod.Patch, $"{Path}/{id}", Input()), HttpStatusCode.NotFound, "not_found");
        await AssertProblem(await Send(stranger, HttpMethod.Delete, $"{Path}/{id}"), HttpStatusCode.NotFound, "not_found");
    }

    [Fact]
    public async Task An_address_of_an_open_order_cannot_be_removed()
    {
        await using var db = fixture.NewDb();
        var order = await db.Orders.AsNoTracking().FirstAsync(o => o.Status != "delivered" && o.Status != "cancelled");
        var address = await db.Addresses.AsNoTracking().SingleAsync(a =>
            a.CustomerId == order.CustomerId && a.Label == order.AddressLabel && a.Line == order.AddressLine);

        var response = await Send(await Token(order.CustomerId), HttpMethod.Delete, $"{Path}/{address.Id}");

        await AssertProblem(response, HttpStatusCode.Conflict, "address_in_use");
    }

    [Fact]
    public async Task Addresses_need_a_token() =>
        await AssertProblem(await fixture.Api.CreateClient().GetAsync(Path), HttpStatusCode.Unauthorized, "unauthenticated");

    [Fact]
    public async Task A_drivers_token_is_refused()
    {
        var driver = await Token(ApiFixture.SidiBrahim, Auth.Apps.Driver);

        await AssertProblem(await Send(driver, HttpMethod.Get, Path), HttpStatusCode.Forbidden, "forbidden");
    }

    private static object Input(
        string label = "Maison", Guid? zoneId = null, double lat = 18.1265, double lng = -15.9558, bool? isDefault = null) => new
        {
            kind = "home",
            label,
            zoneId = zoneId ?? Teyarett,
            line = "Teyarett, îlot B",
            location = new { lat, lng },
            isDefault,
        };

    private async Task<Guid> Add(string token)
    {
        var response = await Send(token, HttpMethod.Post, Path, Input());
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("id").GetGuid();
    }

    private async Task<List<JsonElement>> List(string token) =>
        (await (await Send(token, HttpMethod.Get, Path)).Content.ReadFromJsonAsync<List<JsonElement>>())!;

    private static Guid Default(List<JsonElement> addresses) =>
        Assert.Single(addresses, a => a.GetProperty("isDefault").GetBoolean()).GetProperty("id").GetGuid();

    private Task<HttpResponseMessage> Send(string token, HttpMethod method, string path, object? body = null)
    {
        var request = new HttpRequestMessage(method, path) { Content = body is null ? null : JsonContent.Create(body) };
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token);
        return fixture.Api.CreateClient().SendAsync(request);
    }

    private static async Task<JsonElement> AssertProblem(HttpResponseMessage response, HttpStatusCode status, string code)
    {
        Assert.Equal(status, response.StatusCode);
        var problem = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(code, problem.GetProperty("code").GetString());
        return problem;
    }

    private async Task<string> NewCustomer()
    {
        var id = Guid.CreateVersion7();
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
            await db.SaveChangesAsync();
        }

        return await Token(id);
    }

    private async Task<string> Token(Guid userId, string app = Auth.Apps.Customer)
    {
        var (sessions, scope) = fixture.Resolve<Sessions>();
        using (scope)
        {
            var tokens = sessions.Start(userId, app, new DeviceInfo("Itel", "android", "1.0.0"), ip: null);
            await scope.ServiceProvider.GetRequiredService<ThiyabiDb>().SaveChangesAsync();
            return tokens.AccessToken;
        }
    }
}
