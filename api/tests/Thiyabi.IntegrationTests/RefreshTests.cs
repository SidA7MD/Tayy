using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;

namespace Thiyabi.IntegrationTests;

public sealed class RefreshTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private static readonly DeviceInfo Phone = new("Tecno Spark", "android", "1.0.0");

    [Fact]
    public async Task A_refresh_token_gives_a_new_pair_that_works()
    {
        var first = await SignIn(ApiFixture.Mariem, Auth.Apps.Customer);

        var response = await Renew(first.RefreshToken);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var second = (await response.Content.ReadFromJsonAsync<Tokens>())!;
        Assert.NotEqual(first.RefreshToken, second.RefreshToken);
        Assert.Equal(900, second.ExpiresInSeconds);
        Assert.Equal(HttpStatusCode.OK, (await Profile(second.AccessToken)).StatusCode);
    }

    [Fact]
    public async Task Using_an_old_refresh_token_signs_that_device_out()
    {
        var stolen = await SignIn(ApiFixture.Mariem, Auth.Apps.Customer);
        var current = (await (await Renew(stolen.RefreshToken)).Content.ReadFromJsonAsync<Tokens>())!;
        var later = (await (await Renew(current.RefreshToken)).Content.ReadFromJsonAsync<Tokens>())!;

        await AssertProblem(await Renew(stolen.RefreshToken), HttpStatusCode.Unauthorized, "refresh_reused");

        // Everything that followed the copied token is dead: the latest refresh token and its access token.
        await AssertProblem(await Renew(later.RefreshToken), HttpStatusCode.Unauthorized, "unauthenticated");
        await AssertProblem(await Profile(later.AccessToken), HttpStatusCode.Unauthorized, "unauthenticated");
    }

    [Fact]
    public async Task Another_device_of_the_same_person_stays_signed_in()
    {
        var copied = await SignIn(ApiFixture.Cheikh, Auth.Apps.Customer);
        var otherDevice = await SignIn(ApiFixture.Cheikh, Auth.Apps.Customer);
        await Renew(copied.RefreshToken);

        await AssertProblem(await Renew(copied.RefreshToken), HttpStatusCode.Unauthorized, "refresh_reused");

        Assert.Equal(HttpStatusCode.OK, (await Profile(otherDevice.AccessToken)).StatusCode);
    }

    [Fact]
    public async Task Two_renewals_at_once_with_one_token_let_only_one_through()
    {
        var tokens = await SignIn(ApiFixture.Cheikh, Auth.Apps.Customer);

        var answers = await Task.WhenAll(Renew(tokens.RefreshToken), Renew(tokens.RefreshToken));

        Assert.Single(answers, a => a.StatusCode == HttpStatusCode.OK);
    }

    [Fact]
    public async Task An_unknown_or_expired_refresh_token_asks_to_sign_in_again()
    {
        await AssertProblem(await Renew("bm90LWEtcmVhbC10b2tlbg"), HttpStatusCode.Unauthorized, "unauthenticated");

        var tokens = await SignIn(ApiFixture.Mariem, Auth.Apps.Customer);
        await using (var db = fixture.NewDb())
        {
            await db.Database.ExecuteSqlRawAsync("update sessions set expires_at = now() - interval '1 second' where replaced_by is null and revoked_at is null and device_name like 'Tecno%'");
        }

        await AssertProblem(await Renew(tokens.RefreshToken), HttpStatusCode.Unauthorized, "unauthenticated");
    }

    [Fact]
    public async Task A_missing_refresh_token_is_a_validation_problem()
    {
        var response = await fixture.Api.CreateClient().PostAsJsonAsync("/v1/auth/refresh", new { });

        await AssertProblem(response, HttpStatusCode.BadRequest, "validation_failed");
    }

    [Fact]
    public async Task Signing_out_ends_the_access_and_the_refresh_token_at_once()
    {
        var tokens = await SignIn(ApiFixture.Mariem, Auth.Apps.Customer);
        var request = new HttpRequestMessage(HttpMethod.Post, "/v1/auth/logout");
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", tokens.AccessToken);

        Assert.Equal(HttpStatusCode.NoContent, (await fixture.Api.CreateClient().SendAsync(request)).StatusCode);

        await AssertProblem(await Profile(tokens.AccessToken), HttpStatusCode.Unauthorized, "unauthenticated");
        await AssertProblem(await Renew(tokens.RefreshToken), HttpStatusCode.Unauthorized, "unauthenticated");
    }

    [Fact]
    public async Task A_driver_session_renews_as_a_driver()
    {
        var tokens = await SignIn(ApiFixture.SidiBrahim, Auth.Apps.Driver);

        var renewed = (await (await Renew(tokens.RefreshToken)).Content.ReadFromJsonAsync<Tokens>())!;

        await AssertProblem(await Profile(renewed.AccessToken), HttpStatusCode.Forbidden, "forbidden");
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

    private Task<HttpResponseMessage> Renew(string refreshToken) =>
        fixture.Api.CreateClient().PostAsJsonAsync("/v1/auth/refresh", new { refreshToken });

    private Task<HttpResponseMessage> Profile(string accessToken)
    {
        var request = new HttpRequestMessage(HttpMethod.Get, "/v1/customer/me");
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
        return fixture.Api.CreateClient().SendAsync(request);
    }

    private static async Task AssertProblem(HttpResponseMessage response, HttpStatusCode status, string code)
    {
        Assert.Equal(status, response.StatusCode);
        var problem = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(code, problem.GetProperty("code").GetString());
    }
}
