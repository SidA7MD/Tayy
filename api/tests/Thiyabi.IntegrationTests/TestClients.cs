using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.DependencyInjection;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;

namespace Thiyabi.IntegrationTests;

/// <summary>Clients that are already signed in, and the checks every test repeats.</summary>
internal static class TestClients
{
    /// <summary>A new admin of this role, in a browser that sends the cookie and the CSRF header.</summary>
    public static async Task<HttpClient> AdminAsync(this ApiFixture fixture, string role)
    {
        var id = Guid.CreateVersion7();
        await using (var db = fixture.NewDb())
        {
            db.Users.Add(new User
            {
                Id = id,
                Kind = "admin",
                FullName = "Admin " + role,
                Email = $"{id:N}@thiyabi.mr",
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
            var client = fixture.Api.CreateClient(new WebApplicationFactoryClientOptions
            {
                BaseAddress = new Uri("https://localhost"),
                HandleCookies = false,
            });
            client.DefaultRequestHeaders.Add("Cookie", $"{AdminAuth.Cookie}={cookie}");
            client.DefaultRequestHeaders.Add(AdminAuth.CsrfHeader, AdminAuth.CsrfFor(cookie));
            return client;
        }
    }

    public static Task<HttpClient> CustomerAsync(this ApiFixture fixture, Guid customerId) => fixture.PhoneAsync(customerId, Auth.Apps.Customer);

    public static Task<HttpClient> DriverAsync(this ApiFixture fixture, Guid driverId) => fixture.PhoneAsync(driverId, Auth.Apps.Driver);

    public static Task<HttpClient> LaundryAsync(this ApiFixture fixture, Guid userId) => fixture.PhoneAsync(userId, Auth.Apps.Laundry);

    private static async Task<HttpClient> PhoneAsync(this ApiFixture fixture, Guid userId, string app)
    {
        var (sessions, scope) = fixture.Resolve<Sessions>();
        using (scope)
        {
            var tokens = sessions.Start(userId, app, new DeviceInfo("Itel", "android", "1.0.0"), ip: null);
            await scope.ServiceProvider.GetRequiredService<ThiyabiDb>().SaveChangesAsync();
            return fixture.WithToken(tokens.AccessToken);
        }
    }

    public static HttpClient WithToken(this ApiFixture fixture, string accessToken)
    {
        var client = fixture.Api.CreateClient();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
        return client;
    }

    /// <summary>A write of a phone or the admin that must be safe to repeat.</summary>
    public static Task<HttpResponseMessage> Once(this HttpClient client, string path, object body, Guid? key = null)
    {
        var request = new HttpRequestMessage(HttpMethod.Post, path) { Content = JsonContent.Create(body) };
        request.Headers.Add("Idempotency-Key", (key ?? Guid.NewGuid()).ToString());
        return client.SendAsync(request);
    }

    public static async Task<JsonElement> Json(this Task<HttpResponseMessage> sent, HttpStatusCode status = HttpStatusCode.OK)
    {
        var response = await sent;
        Assert.Equal(status, response.StatusCode);
        return await response.Content.ReadFromJsonAsync<JsonElement>();
    }

    /// <summary>Checks the status and the code, and gives the problem back for its fields.</summary>
    public static async Task<JsonElement> Problem(this Task<HttpResponseMessage> sent, HttpStatusCode status, string code)
    {
        var problem = await sent.Json(status);
        Assert.Equal(code, problem.GetProperty("code").GetString());
        return problem;
    }

    public static IEnumerable<string> Fields(this JsonElement problem) =>
        problem.GetProperty("errors").EnumerateObject().Select(e => e.Name).Order(StringComparer.Ordinal);
}
