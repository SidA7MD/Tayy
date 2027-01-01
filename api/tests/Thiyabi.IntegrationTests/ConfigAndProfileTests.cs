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

public sealed class ConfigAndProfileTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private static readonly Guid Ksar = Guid.Parse("01970000-0000-7000-8000-000000000103");

    [Fact]
    public async Task Config_answers_with_starting_values_then_follows_the_settings()
    {
        var client = fixture.Api.CreateClient();
        var start = await client.GetFromJsonAsync<JsonElement>("/v1/public/config");
        Assert.False(start.GetProperty("maintenance").GetBoolean());
        Assert.Equal(JsonValueKind.Null, start.GetProperty("maintenanceMessage").ValueKind);
        Assert.Equal(4, start.GetProperty("bookingDays").GetInt32());
        Assert.Equal("2026-12", start.GetProperty("termsVersion").GetString());
        Assert.Equal(JsonValueKind.Object, start.GetProperty("minVersion").ValueKind);

        await using (var db = fixture.NewDb())
        {
            db.AppSettings.AddRange(
                new AppSetting { Key = "maintenance", Value = "true", UpdatedAt = DateTime.UtcNow },
                new AppSetting { Key = "maintenanceMessage", Value = """{"ar":"صيانة","fr":"Maintenance"}""", UpdatedAt = DateTime.UtcNow },
                new AppSetting { Key = "minVersion", Value = """{"customer":{"android":"1.2.0"}}""", UpdatedAt = DateTime.UtcNow });
            await db.SaveChangesAsync();
        }

        var changed = await client.GetFromJsonAsync<JsonElement>("/v1/public/config");
        Assert.True(changed.GetProperty("maintenance").GetBoolean());
        Assert.Equal("Maintenance", changed.GetProperty("maintenanceMessage").GetProperty("fr").GetString());
        Assert.Equal("1.2.0", changed.GetProperty("minVersion").GetProperty("customer").GetProperty("android").GetString());

        await using (var db = fixture.NewDb())
        {
            await db.AppSettings.Where(s => s.Key == "maintenance" || s.Key == "maintenanceMessage" || s.Key == "minVersion").ExecuteDeleteAsync();
        }
    }

    [Fact]
    public async Task A_customer_changes_only_what_they_send()
    {
        var token = await NewCustomer();

        var response = await Patch(token, new { locale = "fr", pushOffers = true });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var me = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal("fr", me.GetProperty("locale").GetString());
        Assert.True(me.GetProperty("pushOffers").GetBoolean());
        Assert.Equal("Salka Mint Ahmed", me.GetProperty("fullName").GetString());
        Assert.Equal("teyarett", me.GetProperty("zone").GetProperty("code").GetString());

        me = await (await Patch(token, new { fullName = "  Salka Ahmed  ", zoneId = Ksar })).Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal("Salka Ahmed", me.GetProperty("fullName").GetString());
        Assert.Equal("ksar", me.GetProperty("zone").GetProperty("code").GetString());
        Assert.Equal("fr", me.GetProperty("locale").GetString());
    }

    [Fact]
    public async Task Wrong_fields_are_refused_with_their_names()
    {
        var token = await NewCustomer();

        var response = await Patch(token, new { fullName = "", locale = "en", zoneId = Guid.NewGuid() });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var errors = (await response.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("errors");
        Assert.True(errors.TryGetProperty("fullName", out _));
        Assert.True(errors.TryGetProperty("locale", out _));
        Assert.True(errors.TryGetProperty("zoneId", out _));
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
                Phone = $"+2223{Random.Shared.Next(1000000, 9999999)}",
                Locale = "ar",
                Status = "active",
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow,
            });
            db.CustomerProfiles.Add(new CustomerProfile
            {
                UserId = id,
                ZoneId = Guid.Parse("01970000-0000-7000-8000-000000000101"),
                TermsVersion = "2026-12",
                TermsAcceptedAt = DateTime.UtcNow,
                PushOrders = true,
            });
            await db.SaveChangesAsync();
        }

        var (sessions, scope) = fixture.Resolve<Sessions>();
        using (scope)
        {
            var tokens = sessions.Start(id, Auth.Apps.Customer, new DeviceInfo("Itel", "android", "1.0.0"), ip: null);
            await scope.ServiceProvider.GetRequiredService<ThiyabiDb>().SaveChangesAsync();
            return tokens.AccessToken;
        }
    }

    private Task<HttpResponseMessage> Patch(string token, object body)
    {
        var request = new HttpRequestMessage(HttpMethod.Patch, "/v1/customer/me") { Content = JsonContent.Create(body) };
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token);
        return fixture.Api.CreateClient().SendAsync(request);
    }
}
