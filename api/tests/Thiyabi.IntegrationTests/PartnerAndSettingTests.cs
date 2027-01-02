using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Nodes;
using Microsoft.EntityFrameworkCore;

namespace Thiyabi.IntegrationTests;

/// <summary>"Laveries partenaires" and the settings of "Contrôle de l'application".</summary>
public sealed class PartnerAndSettingTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Laundries = "/v1/admin/laundries";
    private const string Settings = "/v1/admin/settings";
    private static readonly Guid EnNour = Guid.Parse("01970000-0000-7000-8000-000000000401");

    [Fact]
    public async Task The_list_shows_capacity_and_what_is_owed()
    {
        var list = await (await fixture.AdminAsync("dispatcher")).GetAsync(Laundries).Json();

        var enNour = list.EnumerateArray().Single(l => l.GetProperty("id").GetGuid() == EnNour);
        Assert.Equal("En-Nour", enNour.GetProperty("name").GetProperty("fr").GetString());
        Assert.Equal(150, enNour.GetProperty("dailyCapacity").GetInt32());
        Assert.Equal(560, enNour.GetProperty("owed").GetInt32()); // TY-2466 and TY-2463
        Assert.True(enNour.GetProperty("load").GetInt32() >= 19); // TY-2481 is washing there
        Assert.Equal(18.1280, enNour.GetProperty("location").GetProperty("lat").GetDouble(), 4);
    }

    [Fact]
    public async Task A_laundry_is_added_paused_and_its_new_payout_phone_is_in_the_history_without_the_number()
    {
        var owner = await fixture.AdminAsync("owner");
        var created = await owner.PostAsJsonAsync(Laundries, Input()).Json(HttpStatusCode.Created);
        var id = created.GetProperty("id").GetGuid();
        Assert.Equal("active", created.GetProperty("status").GetString());
        Assert.True(created.GetProperty("acceptingJobs").GetBoolean());
        Assert.Equal(0, created.GetProperty("owed").GetInt32());
        Assert.Equal(0, created.GetProperty("load").GetInt32());

        var changed = await owner.PatchAsJsonAsync($"{Laundries}/{id}", Input(status: "paused", payoutPhone: "+22245111222")).Json();

        Assert.Equal("paused", changed.GetProperty("status").GetString());
        Assert.Equal("+22245111222", (await owner.GetAsync($"{Laundries}/{id}").Json()).GetProperty("payoutPhone").GetString());
        await using var db = fixture.NewDb();
        var line = await db.AuditLogs.AsNoTracking().SingleAsync(a => a.EntityId == id && a.Action == "laundry.changed");
        Assert.True(JsonDocument.Parse(line.After!).RootElement.GetProperty("payoutPhoneChanged").GetBoolean());
        Assert.DoesNotContain("45111222", line.After!, StringComparison.Ordinal);
    }

    [Fact]
    public async Task Wrong_laundries_are_refused()
    {
        var owner = await fixture.AdminAsync("owner");

        var problem = await owner.PostAsJsonAsync(Laundries, new { name = new { fr = "Seul" }, phone = "45", dailyCapacity = 0, status = "gone" })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");

        Assert.Equal(["addressLine", "dailyCapacity", "location", "name", "phone", "status"], problem.Fields());
        await owner.PatchAsJsonAsync($"{Laundries}/{Guid.NewGuid()}", Input()).Problem(HttpStatusCode.NotFound, "not_found");
        await owner.GetAsync($"{Laundries}/{Guid.NewGuid()}").Problem(HttpStatusCode.NotFound, "not_found");
        await (await fixture.AdminAsync("support")).GetAsync(Laundries).Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    [Fact]
    public async Task Settings_reach_the_apps_and_a_second_owner_reads_again()
    {
        var owner = await fixture.AdminAsync("owner");
        var (settings, version) = await Read(owner);
        Assert.Equal(10, (int)settings["averagePiecesPerBag"]!);
        settings["deliveryFee"] = 50;
        settings["freeDeliveryFrom"] = 500;
        settings["bookingDays"] = 5;
        settings["minVersion"] = new JsonObject { ["customer"] = new JsonObject { ["android"] = "0.1.0" } };

        var saved = await Put(owner, settings, version).Json();

        Assert.Equal(50, saved.GetProperty("deliveryFee").GetInt32());
        var config = await fixture.Api.CreateClient().GetAsync("/v1/public/config").Json();
        Assert.Equal(5, config.GetProperty("bookingDays").GetInt32());
        Assert.Equal("0.1.0", config.GetProperty("minVersion").GetProperty("customer").GetProperty("android").GetString());
        await Put(owner, settings, version).Problem(HttpStatusCode.PreconditionFailed, "version_conflict");

        // Back to no fee; a null is kept, not read as the old value.
        var (again, next) = await Read(owner);
        again["deliveryFee"] = 0;
        again["freeDeliveryFrom"] = null;
        Assert.Equal(JsonValueKind.Null, (await Put(owner, again, next).Json()).GetProperty("freeDeliveryFrom").ValueKind);
        Assert.Null((await Read(owner)).Settings["freeDeliveryFrom"]);
        await using var db = fixture.NewDb();
        Assert.Equal(2, await db.AuditLogs.CountAsync(a => a.Action == "settings.changed"));
    }

    [Fact]
    public async Task Wrong_settings_and_other_roles_are_refused()
    {
        var owner = await fixture.AdminAsync("owner");
        var (settings, version) = await Read(owner);
        settings["bookingDays"] = 30;
        settings["minVersion"] = new JsonObject { ["customer"] = new JsonObject { ["android"] = "one" } };
        settings["supportWhatsApp"] = "45000000";
        settings.Remove("maintenance");

        var problem = await Put(owner, settings, version).Problem(HttpStatusCode.BadRequest, "validation_failed");

        Assert.Equal(["bookingDays", "maintenance", "minVersion", "supportWhatsApp"], problem.Fields());
        await (await fixture.AdminAsync("dispatcher")).GetAsync(Settings).Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    private static object Input(string? status = null, string? payoutPhone = null) => new
    {
        name = new { ar = "النقاء", fr = "En-Naqa" },
        phone = "+22245000999",
        addressLine = "Teyarett, rue 42-300",
        location = new { lat = 18.12, lng = -15.95 },
        dailyCapacity = 80,
        contractSignedOn = "2026-12-30",
        payoutPhone,
        status,
    };

    private static async Task<(JsonObject Settings, string Version)> Read(HttpClient admin)
    {
        var response = await admin.GetAsync(Settings);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return ((await response.Content.ReadFromJsonAsync<JsonObject>())!, response.Headers.ETag!.ToString());
    }

    private static Task<HttpResponseMessage> Put(HttpClient admin, JsonObject settings, string version)
    {
        var request = new HttpRequestMessage(HttpMethod.Put, Settings) { Content = JsonContent.Create(settings) };
        request.Headers.TryAddWithoutValidation("If-Match", version);
        return admin.SendAsync(request);
    }
}
