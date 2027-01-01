using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database.Entities;

namespace Thiyabi.IntegrationTests;

public sealed class AdminSignInTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Password = "correct horse battery";
    private static int _next;

    [Fact]
    public async Task Password_then_code_sets_a_strict_cookie_and_returns_the_role()
    {
        var admin = await NewAdmin("dispatcher");
        var client = Browser();

        var response = await SignIn(client, admin);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var cookie = response.Headers.GetValues("Set-Cookie").Single(c => c.StartsWith("__Host-thiyabi=", StringComparison.Ordinal)).ToLowerInvariant();
        Assert.Contains("httponly", cookie, StringComparison.Ordinal);
        Assert.Contains("secure", cookie, StringComparison.Ordinal);
        Assert.Contains("samesite=strict", cookie, StringComparison.Ordinal);
        Assert.Contains("path=/", cookie, StringComparison.Ordinal);
        Assert.DoesNotContain("domain=", cookie, StringComparison.Ordinal);

        var session = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(admin.Id, session.GetProperty("userId").GetGuid());
        Assert.Equal("dispatcher", session.GetProperty("role").GetString());
        var permissions = session.GetProperty("permissions").EnumerateArray().Select(p => p.GetString()).ToList();
        Assert.Contains("orders.dispatch", permissions);
        Assert.DoesNotContain("prices.manage", permissions);
        Assert.False(string.IsNullOrEmpty(session.GetProperty("csrfToken").GetString()));
    }

    [Fact]
    public async Task The_cookie_opens_the_session_and_nothing_else_does()
    {
        var admin = await NewAdmin("owner");
        var client = Browser();
        var csrf = (await (await SignIn(client, admin)).Content.ReadFromJsonAsync<JsonElement>()).GetProperty("csrfToken").GetString();

        var session = await client.GetFromJsonAsync<JsonElement>("/v1/auth/admin/session");
        Assert.Equal("owner", session.GetProperty("role").GetString());
        Assert.Equal(csrf, session.GetProperty("csrfToken").GetString());

        await AssertProblem(await Browser().GetAsync("/v1/auth/admin/session"), HttpStatusCode.Unauthorized, "unauthenticated");
    }

    [Fact]
    public async Task Five_wrong_passwords_lock_the_account_for_15_minutes()
    {
        var admin = await NewAdmin("owner");
        for (var i = 0; i < 5; i++)
        {
            await AssertProblem(await Password_(admin.Email, "wrong password!"), HttpStatusCode.Unauthorized, "credentials_invalid");
        }

        await AssertProblem(await Password_(admin.Email, Password), HttpStatusCode.Forbidden, "account_locked");

        await using var db = fixture.NewDb();
        var lockedUntil = (await db.Credentials.SingleAsync(c => c.UserId == admin.Id)).LockedUntil!.Value;
        Assert.InRange(lockedUntil - DateTime.UtcNow, TimeSpan.FromMinutes(14), TimeSpan.FromMinutes(15));
    }

    [Fact]
    public async Task Wrong_codes_count_as_failures_too()
    {
        var admin = await NewAdmin("owner");
        for (var i = 0; i < 3; i++)
        {
            await Password_(admin.Email, "wrong password!");
        }

        for (var i = 0; i < 2; i++)
        {
            var mfaToken = await MfaToken(admin);
            await AssertProblem(await Code(Browser(), mfaToken, "000000"), HttpStatusCode.Unauthorized, "mfa_invalid");
        }

        await AssertProblem(await Password_(admin.Email, Password), HttpStatusCode.Forbidden, "account_locked");
    }

    [Fact]
    public async Task An_unknown_email_gets_the_same_answer_as_a_wrong_password()
    {
        await AssertProblem(await Password_("nobody@thiyabi.mr", Password), HttpStatusCode.Unauthorized, "credentials_invalid");
    }

    [Fact]
    public async Task Signing_out_needs_the_csrf_header_and_then_ends_the_session()
    {
        var admin = await NewAdmin("support");
        var client = Browser();
        var csrf = (await (await SignIn(client, admin)).Content.ReadFromJsonAsync<JsonElement>()).GetProperty("csrfToken").GetString()!;

        await AssertProblem(await client.DeleteAsync("/v1/auth/admin/session"), HttpStatusCode.Forbidden, "forbidden");

        var withHeader = new HttpRequestMessage(HttpMethod.Delete, "/v1/auth/admin/session");
        withHeader.Headers.Add(AdminAuth.CsrfHeader, csrf);
        Assert.Equal(HttpStatusCode.NoContent, (await client.SendAsync(withHeader)).StatusCode);

        await AssertProblem(await client.GetAsync("/v1/auth/admin/session"), HttpStatusCode.Unauthorized, "unauthenticated");
    }

    [Fact]
    public async Task Two_hours_without_activity_end_the_session()
    {
        var admin = await NewAdmin("finance");
        var client = Browser();
        await SignIn(client, admin);
        await using (var db = fixture.NewDb())
        {
            await db.Database.ExecuteSqlInterpolatedAsync(
                $"update sessions set last_used_at = now() - interval '2 hours 1 minute' where user_id = {admin.Id}");
        }

        await AssertProblem(await client.GetAsync("/v1/auth/admin/session"), HttpStatusCode.Unauthorized, "unauthenticated");
    }

    [Fact]
    public void Authenticator_codes_match_the_rfc_6238_test_vector()
    {
        var secret = Encoding.ASCII.GetBytes("12345678901234567890");

        Assert.Equal("287082", Totp.CodeAt(secret, DateTimeOffset.FromUnixTimeSeconds(59)));
        Assert.Equal("081804", Totp.CodeAt(secret, DateTimeOffset.FromUnixTimeSeconds(1111111109)));
        Assert.True(Totp.Verify(secret, "287082", DateTimeOffset.FromUnixTimeSeconds(59 + 30))); // one step late is accepted
        Assert.False(Totp.Verify(secret, "287082", DateTimeOffset.FromUnixTimeSeconds(59 + 90)));
    }

    private sealed record Admin(Guid Id, string Email, byte[] Secret);

    private async Task<Admin> NewAdmin(string role)
    {
        var email = $"admin{Interlocked.Increment(ref _next)}@thiyabi.mr";
        var secret = Totp.NewSecret();
        var (protection, scope) = fixture.Resolve<IDataProtectionProvider>();
        using (scope)
        {
            await using var db = fixture.NewDb();
            var id = Guid.CreateVersion7();
            db.Users.Add(new User
            {
                Id = id,
                Kind = "admin",
                FullName = "Admin " + role,
                Email = email,
                Locale = "fr",
                Status = "active",
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow,
            });
            db.AdminRoles.Add(new AdminRole { UserId = id, Role = role });
            db.Credentials.Add(new Credential
            {
                UserId = id,
                SecretHash = Passwords.Hash(Password),
                TotpSecret = protection.TotpProtector().Protect(secret),
                UpdatedAt = DateTime.UtcNow,
            });
            await db.SaveChangesAsync();
            return new Admin(id, email, secret);
        }
    }

    private HttpClient Browser() =>
        fixture.Api.CreateClient(new WebApplicationFactoryClientOptions { BaseAddress = new Uri("https://localhost"), HandleCookies = true });

    private Task<HttpResponseMessage> Password_(string email, string password) =>
        Browser().PostAsJsonAsync("/v1/auth/admin", new { email, password });

    private async Task<string> MfaToken(Admin admin)
    {
        var response = await Password_(admin.Email, Password);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("mfaToken").GetString()!;
    }

    private static Task<HttpResponseMessage> Code(HttpClient client, string mfaToken, string code) =>
        client.PostAsJsonAsync("/v1/auth/admin/mfa", new { mfaToken, code });

    private async Task<HttpResponseMessage> SignIn(HttpClient client, Admin admin) =>
        await Code(client, await MfaToken(admin), Totp.CodeAt(admin.Secret, DateTimeOffset.UtcNow));

    private static async Task AssertProblem(HttpResponseMessage response, HttpStatusCode status, string code)
    {
        Assert.Equal(status, response.StatusCode);
        var problem = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal(code, problem.GetProperty("code").GetString());
    }
}
