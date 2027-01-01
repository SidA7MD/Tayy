using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.DependencyInjection;
using Tayy.Api.Infrastructure.Auth;
using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Infrastructure.Database.Entities;

namespace Tayy.IntegrationTests;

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
                Email = $"{id:N}@tayy.mr",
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
            await scope.ServiceProvider.GetRequiredService<TayyDb>().SaveChangesAsync();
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

    public static async Task<HttpClient> CustomerAsync(this ApiFixture fixture, Guid customerId)
    {
        var (sessions, scope) = fixture.Resolve<Sessions>();
        using (scope)
        {
            var tokens = sessions.Start(customerId, Auth.Apps.Customer, new DeviceInfo("Itel", "android", "1.0.0"), ip: null);
            await scope.ServiceProvider.GetRequiredService<TayyDb>().SaveChangesAsync();
            var client = fixture.Api.CreateClient();
            client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", tokens.AccessToken);
            return client;
        }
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
