using System.Buffers.Text;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;

namespace Thiyabi.IntegrationTests;

public sealed class TokenTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private static readonly DeviceInfo Phone = new("Samsung A15", "android", "1.0.0");

    [Fact]
    public async Task Zones_are_public_with_both_names_and_cached_for_a_minute()
    {
        var response = await fixture.Api.CreateClient().GetAsync("/v1/public/zones");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(TimeSpan.FromSeconds(60), response.Headers.CacheControl?.MaxAge);
        var zones = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(3, zones.GetArrayLength());
        var teyarett = zones[0];
        Assert.Equal("teyarett", teyarett.GetProperty("code").GetString());
        Assert.Equal("تيارت", teyarett.GetProperty("name").GetProperty("ar").GetString());
        Assert.Equal("Teyarett", teyarett.GetProperty("name").GetProperty("fr").GetString());
        Assert.True(teyarett.GetProperty("isOpen").GetBoolean());
    }

    [Fact]
    public async Task A_customer_token_opens_the_profile()
    {
        var tokens = await SignIn(ApiFixture.Mariem, Auth.Apps.Customer);

        var response = await Get("/v1/customer/me", tokens.AccessToken);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var me = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(ApiFixture.Mariem, me.GetProperty("id").GetGuid());
        Assert.Equal("Mariem Ahmed", me.GetProperty("fullName").GetString());
        Assert.Equal("+22222000031", me.GetProperty("phone").GetString());
        Assert.Equal("teyarett", me.GetProperty("zone").GetProperty("code").GetString());
        Assert.Equal("ar", me.GetProperty("locale").GetString());
        Assert.True(me.GetProperty("pushOrders").GetBoolean());
        Assert.Equal(900, tokens.ExpiresInSeconds);
    }

    [Fact]
    public async Task Without_a_token_it_is_unauthenticated()
    {
        await AssertProblem(await Get("/v1/customer/me", token: null), HttpStatusCode.Unauthorized, "unauthenticated");
    }

    [Fact]
    public async Task A_forged_token_is_unauthenticated()
    {
        var tokens = await SignIn(ApiFixture.Mariem, Auth.Apps.Customer);
        var forged = tokens.AccessToken[..^4] + (tokens.AccessToken.EndsWith("AAAA", StringComparison.Ordinal) ? "BBBB" : "AAAA");

        await AssertProblem(await Get("/v1/customer/me", forged), HttpStatusCode.Unauthorized, "unauthenticated");
    }

    [Fact]
    public async Task An_expired_token_is_unauthenticated()
    {
        var (key, scope) = fixture.Resolve<Auth.SigningKey>();
        using (scope)
        {
            await using var db = fixture.NewDb();
            var anHourAgo = new Clock(DateTimeOffset.UtcNow.AddHours(-1));
            var sessions = new Sessions(db, anHourAgo, key, scope.ServiceProvider.GetRequiredService<IOptions<Auth.JwtOptions>>());
            var tokens = sessions.Start(ApiFixture.Mariem, Auth.Apps.Customer, Phone, ip: null);
            await db.SaveChangesAsync();

            await AssertProblem(await Get("/v1/customer/me", tokens.AccessToken), HttpStatusCode.Unauthorized, "unauthenticated");
        }
    }

    [Fact]
    public async Task A_driver_token_is_refused_on_customer_paths_even_for_the_same_person()
    {
        var tokens = await SignIn(ApiFixture.SidiBrahim, Auth.Apps.Driver);

        await AssertProblem(await Get("/v1/customer/me", tokens.AccessToken), HttpStatusCode.Forbidden, "forbidden");
    }

    [Fact]
    public async Task The_session_keeps_only_a_hash_of_the_refresh_token()
    {
        var tokens = await SignIn(ApiFixture.Cheikh, Auth.Apps.Customer);

        await using var db = fixture.NewDb();
        var hash = SHA256.HashData(Base64Url.DecodeFromChars(tokens.RefreshToken));
        var session = await db.Sessions.SingleAsync(s => s.RefreshTokenHash == hash);
        Assert.Equal(ApiFixture.Cheikh, session.UserId);
        Assert.Equal(Auth.Apps.Customer, session.App);
        Assert.Equal("Samsung A15 · android · 1.0.0", session.DeviceName);
        Assert.Equal(60, (int)Math.Round((session.ExpiresAt - session.CreatedAt).TotalDays));
    }

    private async Task<Tokens> SignIn(Guid userId, string app)
    {
        var (sessions, scope) = fixture.Resolve<Sessions>();
        using (scope)
        {
            var tokens = sessions.Start(userId, app, Phone, ip: null);
            await scope.ServiceProvider.GetRequiredService<ThiyabiDb>().SaveChangesAsync();
            return tokens;
        }
    }

    private Task<HttpResponseMessage> Get(string path, string? token)
    {
        var request = new HttpRequestMessage(HttpMethod.Get, path);
        if (token is not null)
        {
            request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token);
        }

        return fixture.Api.CreateClient().SendAsync(request);
    }

    private static async Task AssertProblem(HttpResponseMessage response, HttpStatusCode status, string code)
    {
        Assert.Equal(status, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
        var problem = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(code, problem.GetProperty("code").GetString());
    }

    private sealed class Clock(DateTimeOffset now) : TimeProvider
    {
        public override DateTimeOffset GetUtcNow() => now;
    }
}
