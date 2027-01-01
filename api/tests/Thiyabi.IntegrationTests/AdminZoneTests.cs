using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;

namespace Thiyabi.IntegrationTests;

public sealed class AdminZoneTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Path = "/v1/admin/zones";
    private static readonly double[][] Square = [[-15.99, 18.08], [-15.97, 18.08], [-15.97, 18.10], [-15.99, 18.10], [-15.99, 18.08]];
    private static int _next;

    [Theory]
    [InlineData("owner")]
    [InlineData("dispatcher")]
    public async Task A_new_district_opens_with_its_outline(string role)
    {
        var cookie = await NewAdmin(role);
        var code = NewCode();

        var response = await Send(cookie, HttpMethod.Post, Path, Input(code, isOpen: true, Area(Square)));

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var zone = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(code, zone.GetProperty("code").GetString());
        Assert.Equal("عرفات", zone.GetProperty("name").GetProperty("ar").GetString());
        Assert.True(zone.GetProperty("isOpen").GetBoolean());

        var id = zone.GetProperty("id").GetGuid();
        Assert.True(await Covers(id, lng: -15.98, lat: 18.09));
        Assert.False(await Covers(id, lng: -15.95, lat: 18.09));
        var list = await (await Send(cookie, HttpMethod.Get, Path)).Content.ReadFromJsonAsync<List<JsonElement>>();
        Assert.Contains(list!, z => z.GetProperty("id").GetGuid() == id);
    }

    [Fact]
    public async Task A_change_without_an_outline_keeps_the_one_it_has()
    {
        var cookie = await NewAdmin("owner");
        var code = NewCode();
        var id = await Create(cookie, Input(code, isOpen: true, Area(Square)));

        var response = await Send(cookie, HttpMethod.Patch, $"{Path}/{id}", Input(code, isOpen: false));

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.False((await response.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("isOpen").GetBoolean());
        Assert.True(await Covers(id, lng: -15.98, lat: 18.09));
    }

    [Fact]
    public async Task A_district_cannot_open_without_an_outline()
    {
        var cookie = await NewAdmin("owner");
        var code = NewCode();
        var id = await Create(cookie, Input(code, isOpen: false));

        var response = await Send(cookie, HttpMethod.Patch, $"{Path}/{id}", Input(code, isOpen: true));

        await AssertWrong(response, "area", "required_to_open");
    }

    [Fact]
    public async Task Broken_outlines_are_refused()
    {
        var cookie = await NewAdmin("owner");
        object[] broken =
        [
            new { type = "Polygon", coordinates = new[] { Square } },
            new { type = "MultiPolygon" },
            new { type = "MultiPolygon", coordinates = Array.Empty<object>() },
            Area(Square[..4]),                                                                     // does not close
            Area([[-15.99, 18.08], [-15.97, 18.10], [-15.97, 18.08], [-15.99, 18.10], [-15.99, 18.08]]), // crosses itself
            Area([[-195, 18.08], [-15.97, 18.08], [-15.97, 18.10], [-195, 18.08]]),                // off the map
            "somewhere",
        ];

        foreach (var area in broken)
        {
            await AssertWrong(await Send(cookie, HttpMethod.Post, Path, Input(NewCode(), isOpen: true, area)), "area", "invalid");
        }
    }

    [Fact]
    public async Task Wrong_fields_and_a_taken_code_are_refused()
    {
        var cookie = await NewAdmin("owner");

        var response = await Send(cookie, HttpMethod.Post, Path, new { code = "Tevragh Zeina", name = new { ar = "تفرغ زينة" } });
        await AssertWrong(response, "code", "format");
        await AssertWrong(response, "name", "length:1-60");
        await AssertWrong(response, "isOpen", "required");

        await AssertWrong(await Send(cookie, HttpMethod.Post, Path, Input("teyarett", isOpen: false)), "code", "taken");
    }

    [Fact]
    public async Task An_unknown_district_is_not_found() =>
        await AssertProblem(
            await Send(await NewAdmin("owner"), HttpMethod.Patch, $"{Path}/{Guid.NewGuid()}", Input(NewCode(), isOpen: false)),
            HttpStatusCode.NotFound, "not_found");

    [Theory]
    [InlineData("support")]
    [InlineData("finance")]
    public async Task Other_roles_are_refused(string role)
    {
        var cookie = await NewAdmin(role);

        await AssertProblem(await Send(cookie, HttpMethod.Get, Path), HttpStatusCode.Forbidden, "forbidden");
        await AssertProblem(await Send(cookie, HttpMethod.Post, Path, Input(NewCode(), isOpen: false)), HttpStatusCode.Forbidden, "forbidden");
    }

    [Fact]
    public async Task Nobody_enters_without_a_session()
    {
        await AssertProblem(await Send(null, HttpMethod.Get, Path), HttpStatusCode.Unauthorized, "unauthenticated");
        await AssertProblem(await Send(null, HttpMethod.Post, Path, Input(NewCode(), isOpen: false)),
            HttpStatusCode.Unauthorized, "unauthenticated");
    }

    private static string NewCode() => $"district_{Interlocked.Increment(ref _next)}";

    private static object Area(double[][] ring) => new { type = "MultiPolygon", coordinates = new[] { new[] { ring } } };

    private static object Input(string code, bool isOpen, object? area = null) =>
        new { code, name = new { ar = "عرفات", fr = "Arafat" }, isOpen, area };

    private async Task<Guid> Create(string cookie, object input)
    {
        var response = await Send(cookie, HttpMethod.Post, Path, input);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("id").GetGuid();
    }

    private async Task<bool> Covers(Guid zoneId, double lng, double lat)
    {
        await using var db = fixture.NewDb();
        return (await db.Database.SqlQuery<bool>($"""
            select ST_Covers(area, ST_SetSRID(ST_MakePoint({lng}, {lat}), 4326)::geography) as "Value" from zones where id = {zoneId}
            """).ToListAsync()).Single();
    }

    private Task<HttpResponseMessage> Send(string? cookie, HttpMethod method, string path, object? body = null)
    {
        var client = fixture.Api.CreateClient(new WebApplicationFactoryClientOptions
        {
            BaseAddress = new Uri("https://localhost"),
            HandleCookies = false,
        });
        var request = new HttpRequestMessage(method, path) { Content = body is null ? null : JsonContent.Create(body) };
        if (cookie is not null)
        {
            request.Headers.Add("Cookie", $"{AdminAuth.Cookie}={cookie}");
            request.Headers.Add(AdminAuth.CsrfHeader, AdminAuth.CsrfFor(cookie));
        }

        return client.SendAsync(request);
    }

    private static async Task AssertProblem(HttpResponseMessage response, HttpStatusCode status, string code)
    {
        Assert.Equal(status, response.StatusCode);
        var problem = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(code, problem.GetProperty("code").GetString());
    }

    private static async Task AssertWrong(HttpResponseMessage response, string field, string reason)
    {
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = JsonDocument.Parse(await response.Content.ReadAsStringAsync()).RootElement;
        Assert.Equal("validation_failed", problem.GetProperty("code").GetString());
        Assert.Equal(reason, problem.GetProperty("errors").GetProperty(field)[0].GetString());
    }

    /// <summary>An admin who is already signed in; returns the session cookie.</summary>
    private async Task<string> NewAdmin(string role)
    {
        var id = Guid.CreateVersion7();
        await using (var db = fixture.NewDb())
        {
            db.Users.Add(new User
            {
                Id = id,
                Kind = "admin",
                FullName = "Admin " + role,
                Email = $"zones{Interlocked.Increment(ref _next)}@thiyabi.mr",
                Locale = "fr",
                Status = "active",
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow,
            });
            db.AdminRoles.Add(new AdminRole { UserId = id, Role = role });
            await db.SaveChangesAsync();
        }

        var (sessions, scope) = fixture.Resolve<AdminSessions>();
        using (scope)
        {
            var cookie = sessions.Start(id, "Test", ip: null, new DefaultHttpContext().Response);
            await scope.ServiceProvider.GetRequiredService<ThiyabiDb>().SaveChangesAsync();
            return cookie;
        }
    }
}
