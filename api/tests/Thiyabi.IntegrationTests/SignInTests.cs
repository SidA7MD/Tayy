using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database.Entities;

namespace Thiyabi.IntegrationTests;

// The fixed code 0000 stands in for ChinqIT. Each test uses its own phones, since the database is shared.
public sealed class SignInTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Teyarett = "01970000-0000-7000-8000-000000000101";
    private static readonly object Device = new { name = "Samsung A15", platform = "android", appVersion = "1.0.0" };
    private static int _nextPhone = 1000000;

    [Fact]
    public async Task A_known_customer_signs_in_with_the_code_and_the_tokens_open_the_profile()
    {
        var challenge = await RequestCode("+22222000031");
        var result = await Verify(challenge, "0000");

        Assert.Equal(HttpStatusCode.OK, result.StatusCode);
        var body = await Json(result);
        Assert.Equal("signed_in", body.GetProperty("outcome").GetString());
        Assert.Equal(JsonValueKind.Null, body.GetProperty("signupToken").ValueKind);
        var me = await Profile(body.GetProperty("tokens").GetProperty("accessToken").GetString()!);
        Assert.Equal("Mariem Ahmed", me.GetProperty("fullName").GetString());
    }

    [Fact]
    public async Task A_new_phone_signs_up_and_lands_signed_in()
    {
        var phone = NewPhone();
        var verified = await Json(await Verify(await RequestCode(phone), "0000"));
        Assert.Equal("signup_required", verified.GetProperty("outcome").GetString());
        Assert.Equal(JsonValueKind.Null, verified.GetProperty("tokens").ValueKind);

        var signedUp = await SignUp(verified.GetProperty("signupToken").GetString()!, "2026-12");

        Assert.Equal(HttpStatusCode.Created, signedUp.StatusCode);
        var tokens = await Json(signedUp);
        Assert.Equal(900, tokens.GetProperty("expiresInSeconds").GetInt32());
        var me = await Profile(tokens.GetProperty("accessToken").GetString()!);
        Assert.Equal("Khadijetou Mint Ali", me.GetProperty("fullName").GetString());
        Assert.Equal(phone, me.GetProperty("phone").GetString());
        Assert.Equal("teyarett", me.GetProperty("zone").GetProperty("code").GetString());
        Assert.Equal("fr", me.GetProperty("locale").GetString());
    }

    [Fact]
    public async Task Someone_who_ordered_by_phone_signs_up_and_keeps_the_same_account()
    {
        var phone = NewPhone();
        var id = Guid.CreateVersion7();
        await using (var db = fixture.NewDb())
        {
            db.Users.Add(new User
            {
                Id = id,
                Kind = "customer",
                FullName = "Khadi",
                Phone = phone,
                Locale = "ar",
                Status = "active",
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow,
            });
            await db.SaveChangesAsync();
        }

        var verified = await Json(await Verify(await RequestCode(phone), "0000"));
        Assert.Equal("signup_required", verified.GetProperty("outcome").GetString());
        var tokens = await Json(await SignUp(verified.GetProperty("signupToken").GetString()!, "2026-12"));

        var me = await Profile(tokens.GetProperty("accessToken").GetString()!);
        Assert.Equal("Khadijetou Mint Ali", me.GetProperty("fullName").GetString());
        await using var after = fixture.NewDb();
        Assert.Equal(id, (await after.Users.AsNoTracking().SingleAsync(u => u.Phone == phone)).Id);
    }

    [Fact]
    public async Task Asking_for_a_code_looks_the_same_for_a_known_and_an_unknown_phone()
    {
        var known = await Json(await Post("/v1/auth/otp", new { phone = "+22222000032", purpose = "login" }));
        var unknown = await Json(await Post("/v1/auth/otp", new { phone = NewPhone(), purpose = "login" }));

        foreach (var field in new[] { "codeLength", "channel", "resendAfterSeconds", "expiresInSeconds" })
        {
            Assert.Equal(known.GetProperty(field).ToString(), unknown.GetProperty(field).ToString());
        }

        Assert.Equal("whatsapp", known.GetProperty("channel").GetString());
        Assert.Equal(4, known.GetProperty("codeLength").GetInt32());
    }

    [Fact]
    public async Task Five_wrong_codes_end_the_code()
    {
        var challenge = await RequestCode(NewPhone());
        for (var i = 0; i < 5; i++)
        {
            await AssertProblem(await Verify(challenge, "9999"), HttpStatusCode.UnprocessableEntity, "otp_invalid");
        }

        await AssertProblem(await Verify(challenge, "0000"), HttpStatusCode.UnprocessableEntity, "otp_attempts_exhausted");
    }

    [Fact]
    public async Task An_expired_or_used_code_is_refused()
    {
        var expired = await RequestCode(NewPhone());
        await using (var db = fixture.NewDb())
        {
            await db.Database.ExecuteSqlInterpolatedAsync($"update otp_challenges set expires_at = now() - interval '1 second' where id = {expired}");
        }

        await AssertProblem(await Verify(expired, "0000"), HttpStatusCode.UnprocessableEntity, "otp_expired");

        var used = await RequestCode(NewPhone());
        Assert.Equal(HttpStatusCode.OK, (await Verify(used, "0000")).StatusCode);
        await AssertProblem(await Verify(used, "0000"), HttpStatusCode.UnprocessableEntity, "otp_expired");
    }

    [Fact]
    public async Task A_phone_gets_3_codes_in_15_minutes()
    {
        var phone = NewPhone();
        for (var i = 0; i < 3; i++)
        {
            Assert.Equal(HttpStatusCode.OK, (await Post("/v1/auth/otp", new { phone, purpose = "login" })).StatusCode);
            await SkipResendWait(phone);
        }

        await AssertProblem(await Post("/v1/auth/otp", new { phone, purpose = "login" }), HttpStatusCode.TooManyRequests, "rate_limited");
    }

    [Fact]
    public async Task A_phone_waits_30_seconds_before_another_code()
    {
        var phone = NewPhone();
        await RequestCode(phone);

        await AssertProblem(await Post("/v1/auth/otp", new { phone, purpose = "login" }), HttpStatusCode.TooManyRequests, "rate_limited");
    }

    [Fact]
    public async Task A_phone_gets_10_codes_a_day()
    {
        var phone = NewPhone();
        await AddPastCodes(phone, address: null, count: 10, age: TimeSpan.FromHours(2));

        await AssertProblem(await Post("/v1/auth/otp", new { phone, purpose = "login" }), HttpStatusCode.TooManyRequests, "rate_limited");
    }

    [Fact]
    public async Task An_address_gets_20_codes_an_hour_whatever_the_phones()
    {
        var address = "10.20.30.40";
        for (var i = 0; i < 20; i++)
        {
            await AddPastCodes(NewPhone(), IPAddress.Parse(address), count: 1, age: TimeSpan.FromMinutes(30));
        }

        await AssertProblem(await Post("/v1/auth/otp", new { phone = NewPhone(), purpose = "login" }, address),
            HttpStatusCode.TooManyRequests, "rate_limited");
        Assert.Equal(HttpStatusCode.OK, (await Post("/v1/auth/otp", new { phone = NewPhone(), purpose = "login" }, "10.20.30.41")).StatusCode);
    }

    [Fact]
    public async Task A_blocked_phone_gets_no_code()
    {
        var phone = NewPhone();
        await using (var db = fixture.NewDb())
        {
            db.Users.Add(new User
            {
                Id = Guid.CreateVersion7(),
                Kind = "customer",
                FullName = "Bloqué",
                Phone = phone,
                Locale = "ar",
                Status = "blocked",
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow,
            });
            await db.SaveChangesAsync();
        }

        await AssertProblem(await Post("/v1/auth/otp", new { phone, purpose = "login" }), HttpStatusCode.Forbidden, "phone_blocked");
    }

    [Fact]
    public async Task Only_mauritanian_numbers_get_a_code()
    {
        var response = await Post("/v1/auth/otp", new { phone = "+33612345678", purpose = "login" });

        var problem = await AssertProblem(response, HttpStatusCode.BadRequest, "validation_failed");
        Assert.True(problem.GetProperty("errors").TryGetProperty("phone", out _));
    }

    [Fact]
    public async Task A_driver_phone_still_signs_up_as_a_customer()
    {
        var verified = await Json(await Verify(await RequestCode("+22236000011"), "0000"));

        Assert.Equal("signup_required", verified.GetProperty("outcome").GetString());
    }

    [Fact]
    public async Task Sign_up_refuses_a_bad_token_old_terms_and_a_second_use()
    {
        await AssertProblem(await SignUp("not-a-token", "2026-12"), HttpStatusCode.UnprocessableEntity, "signup_token_invalid");

        var token = (await Json(await Verify(await RequestCode(NewPhone()), "0000"))).GetProperty("signupToken").GetString()!;
        await AssertProblem(await SignUp(token, "2025-01"), HttpStatusCode.UnprocessableEntity, "terms_outdated");

        Assert.Equal(HttpStatusCode.Created, (await SignUp(token, "2026-12")).StatusCode);
        await AssertProblem(await SignUp(token, "2026-12"), HttpStatusCode.UnprocessableEntity, "signup_token_invalid");
    }

    private static string NewPhone() => $"+2224{Interlocked.Increment(ref _nextPhone):D7}";

    private async Task<Guid> RequestCode(string phone)
    {
        var response = await Post("/v1/auth/otp", new { phone, purpose = "login" });
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await Json(response)).GetProperty("challengeId").GetGuid();
    }

    private Task<HttpResponseMessage> Verify(Guid challengeId, string code) =>
        Post("/v1/auth/otp/verify", new { challengeId, code, device = Device });

    private Task<HttpResponseMessage> SignUp(string signupToken, string terms) => Post("/v1/auth/signup", new
    {
        signupToken,
        fullName = "Khadijetou Mint Ali",
        zoneId = Teyarett,
        acceptedTermsVersion = terms,
        locale = "fr",
        device = Device,
    });

    private async Task<JsonElement> Profile(string accessToken)
    {
        var request = new HttpRequestMessage(HttpMethod.Get, "/v1/customer/me");
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
        var response = await fixture.Api.CreateClient().SendAsync(request);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return await Json(response);
    }

    private Task<HttpResponseMessage> Post(string path, object body, string? address = null)
    {
        var request = new HttpRequestMessage(HttpMethod.Post, path) { Content = JsonContent.Create(body) };
        if (address is not null)
        {
            request.Headers.Add(ApiFixture.AddressHeader, address);
        }

        return fixture.Api.CreateClient().SendAsync(request);
    }

    private async Task SkipResendWait(string phone)
    {
        await using var db = fixture.NewDb();
        await db.Database.ExecuteSqlInterpolatedAsync($"update otp_challenges set resend_after = now() - interval '1 second' where phone = {phone}");
    }

    private async Task AddPastCodes(string phone, IPAddress? address, int count, TimeSpan age)
    {
        await using var db = fixture.NewDb();
        for (var i = 0; i < count; i++)
        {
            var at = DateTime.UtcNow - age;
            db.OtpChallenges.Add(new OtpChallenge
            {
                Id = Guid.CreateVersion7(),
                Phone = phone,
                Purpose = "login",
                Channel = "whatsapp",
                CodeLength = 4,
                MaxAttempts = 5,
                ResendAfter = at.AddSeconds(30),
                ExpiresAt = at.AddMinutes(5),
                Ip = address,
                CreatedAt = at,
            });
        }

        await db.SaveChangesAsync();
    }

    private static async Task<JsonElement> Json(HttpResponseMessage response) =>
        await response.Content.ReadFromJsonAsync<JsonElement>();

    private static async Task<JsonElement> AssertProblem(HttpResponseMessage response, HttpStatusCode status, string code)
    {
        Assert.Equal(status, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
        var problem = await Json(response);
        Assert.Equal(code, problem.GetProperty("code").GetString());
        return problem;
    }
}
