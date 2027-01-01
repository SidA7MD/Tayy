using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;

namespace Thiyabi.IntegrationTests;

/// <summary>A driver's account from the admin to the first sign-in: PIN handed over, changed, locked and reset.</summary>
public sealed class DriverAccountTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Drivers = "/v1/admin/drivers";
    private static readonly Guid Teyarett = Guid.Parse("01970000-0000-7000-8000-000000000101");

    [Fact]
    public async Task The_list_shows_the_drivers_with_the_cash_they_hold()
    {
        var list = await (await fixture.AdminAsync("dispatcher")).GetAsync(Drivers).Json();

        var sidi = list.EnumerateArray().Single(d => d.GetProperty("id").GetGuid() == ApiFixture.SidiBrahim);
        Assert.Equal("Sidi Brahim", sidi.GetProperty("fullName").GetString());
        Assert.Equal(328, sidi.GetProperty("cashOnHand").GetInt32()); // TY-2466
        Assert.Equal(10_000, sidi.GetProperty("cashLimit").GetInt32());
        Assert.Equal("teyarett", sidi.GetProperty("zones")[0].GetProperty("code").GetString());
        await (await fixture.AdminAsync("support")).GetAsync(Drivers).Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    [Fact]
    public async Task A_new_driver_must_change_the_PIN_before_anything_else_works()
    {
        var (id, phone, pin) = await NewDriver();

        var first = await SignIn(phone, pin).Json();
        Assert.True(first.GetProperty("mustChangePin").GetBoolean());
        var driver = fixture.WithToken(AccessToken(first));
        await driver.GetAsync("/v1/driver/me").Problem(HttpStatusCode.Forbidden, "forbidden");
        await Change(driver, pin, "123456").Problem(HttpStatusCode.UnprocessableEntity, "pin_too_simple");
        await Change(driver, "000111", "482913").Problem(HttpStatusCode.Unauthorized, "credentials_invalid");
        Assert.Equal(["newPin"], (await Change(driver, pin, pin).Problem(HttpStatusCode.BadRequest, "validation_failed")).Fields());

        var other = fixture.WithToken(AccessToken(await SignIn(phone, pin).Json()));
        Assert.Equal(HttpStatusCode.NoContent, (await Change(driver, pin, "482913")).StatusCode);

        // The same token works at once, and the other phone is signed out.
        Assert.Equal("Ahmed Salem", (await driver.GetAsync("/v1/driver/me").Json()).GetProperty("fullName").GetString());
        await Change(other, "482913", "739105").Problem(HttpStatusCode.Unauthorized, "unauthenticated");
        await SignIn(phone, pin).Problem(HttpStatusCode.Unauthorized, "credentials_invalid");
        Assert.False((await SignIn(phone, "482913").Json()).GetProperty("mustChangePin").GetBoolean());
        await using var db = fixture.NewDb();
        Assert.DoesNotContain("482913", (await db.Credentials.AsNoTracking().SingleAsync(c => c.UserId == id)).SecretHash, StringComparison.Ordinal);
    }

    [Fact]
    public async Task Five_wrong_PINs_lock_and_a_reset_unlocks_with_a_new_one()
    {
        var (id, phone, pin) = await NewDriver();
        var signedIn = fixture.WithToken(AccessToken(await SignIn(phone, pin).Json()));
        var wrong = pin == "905172" ? "905173" : "905172";
        for (var i = 0; i < 5; i++)
        {
            await SignIn(phone, wrong).Problem(HttpStatusCode.Unauthorized, "credentials_invalid");
        }

        await SignIn(phone, pin).Problem(HttpStatusCode.Forbidden, "account_locked");
        var admin = await fixture.AdminAsync("owner");
        var reset = await admin.PostAsync($"/v1/admin/users/{id}/reset-pin", null).Json();

        Assert.Equal(id, reset.GetProperty("userId").GetGuid());
        var fresh = reset.GetProperty("temporaryPin").GetString()!;
        Assert.True((await SignIn(phone, fresh).Json()).GetProperty("mustChangePin").GetBoolean());
        await Change(signedIn, fresh, "482913").Problem(HttpStatusCode.Unauthorized, "unauthenticated");
        await admin.PostAsync($"/v1/admin/users/{ApiFixture.Mariem}/reset-pin", null).Problem(HttpStatusCode.NotFound, "not_found");
        await using var db = fixture.NewDb();
        Assert.Equal(1, await db.AuditLogs.CountAsync(a => a.EntityId == id && a.Action == "pin.reset" && a.After == null));
    }

    [Fact]
    public async Task An_unknown_phone_and_the_wrong_app_answer_like_a_wrong_PIN()
    {
        var (_, phone, pin) = await NewDriver();

        await SignIn("+22236777777", "482913").Problem(HttpStatusCode.Unauthorized, "credentials_invalid");
        await SignIn(phone, pin, app: "laundry").Problem(HttpStatusCode.Unauthorized, "credentials_invalid");
        var problem = await SignIn("36777777", "12345", app: "admin").Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["app", "phone", "pin"], problem.Fields());
    }

    [Fact]
    public async Task A_driver_is_changed_and_blocked_which_signs_the_phone_out()
    {
        var admin = await fixture.AdminAsync("owner");
        var (id, phone, pin) = await NewDriver();
        var driver = fixture.WithToken(AccessToken(await SignIn(phone, pin).Json()));

        var changed = await admin.PatchAsJsonAsync($"{Drivers}/{id}", Input(phone, cashLimit: 0, status: "blocked")).Json();

        Assert.Equal("blocked", changed.GetProperty("status").GetString());
        Assert.Equal(0, changed.GetProperty("cashLimit").GetInt32());
        await Change(driver, pin, "482913").Problem(HttpStatusCode.Unauthorized, "unauthenticated");
        await SignIn(phone, pin).Problem(HttpStatusCode.Forbidden, "account_locked");
        await admin.PatchAsJsonAsync($"{Drivers}/{Guid.NewGuid()}", Input(phone)).Problem(HttpStatusCode.NotFound, "not_found");
    }

    [Fact]
    public async Task A_driver_goes_on_and_off_duty()
    {
        var driver = await fixture.DriverAsync(Guid.Parse("01970000-0000-7000-8000-000000000012"));

        Assert.False((await driver.PutAsJsonAsync("/v1/driver/duty", new { onDuty = false }).Json()).GetProperty("onDuty").GetBoolean());
        Assert.True((await driver.PutAsJsonAsync("/v1/driver/duty", new { onDuty = true }).Json()).GetProperty("onDuty").GetBoolean());
        await driver.PutAsJsonAsync("/v1/driver/duty", new { }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        await (await fixture.CustomerAsync(ApiFixture.Mariem)).GetAsync("/v1/driver/me").Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    [Fact]
    public async Task Wrong_drivers_are_refused()
    {
        var admin = await fixture.AdminAsync("owner");

        var used = await admin.PostAsJsonAsync(Drivers, Input("+22236000011")).Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["phone"], used.Fields());
        var empty = await admin.PostAsJsonAsync(Drivers, new { phone = "1", zoneIds = new[] { Guid.NewGuid() }, status = "x" })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["fullName", "phone", "status", "vehicle", "zoneIds"], empty.Fields());
        await (await fixture.AdminAsync("finance")).PostAsJsonAsync(Drivers, Input("+22236555555")).Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    [Theory]
    [InlineData("123456", true)]
    [InlineData("987654", true)]
    [InlineData("111111", true)]
    [InlineData("121212", true)]
    [InlineData("274274", true)]
    [InlineData("482913", false)]
    public void Obvious_PINs_are_too_simple(string pin, bool simple) => Assert.Equal(simple, Pins.TooSimple(pin));

    private static string AccessToken(JsonElement signIn) => signIn.GetProperty("tokens").GetProperty("accessToken").GetString()!;

    private async Task<(Guid Id, string Phone, string Pin)> NewDriver()
    {
        var phone = $"+2223{Random.Shared.Next(1_000_000, 9_999_999)}";
        var created = await (await fixture.AdminAsync("dispatcher")).PostAsJsonAsync(Drivers, Input(phone)).Json(HttpStatusCode.Created);
        return (created.GetProperty("userId").GetGuid(), phone, created.GetProperty("temporaryPin").GetString()!);
    }

    private static object Input(string phone, int? cashLimit = null, string? status = null) =>
        new { fullName = "Ahmed Salem", phone, vehicle = "Moto", plate = "1111 AA 00", zoneIds = new[] { Teyarett }, cashLimit, status };

    private Task<HttpResponseMessage> SignIn(string phone, string pin, string app = "driver") =>
        fixture.Api.CreateClient().PostAsJsonAsync("/v1/auth/pin",
            new { app, phone, pin, device = new { name = "Itel", platform = "android", appVersion = "1.0.0" } });

    private static Task<HttpResponseMessage> Change(HttpClient driver, string currentPin, string newPin) =>
        driver.PostAsJsonAsync("/v1/auth/pin/change", new { currentPin, newPin });
}
