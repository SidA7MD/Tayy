using System.Net;
using System.Security.Cryptography;
using System.Text.Json;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.DependencyInjection;
using Testcontainers.PostgreSql;

namespace Thiyabi.IntegrationTests;

public sealed class ErrorAndHealthTests : IAsyncLifetime
{
    private readonly PostgreSqlContainer _server = new PostgreSqlBuilder("postgis/postgis:17-3.5").Build();
    private ApiFactory _api = null!;

    public async Task InitializeAsync()
    {
        await _server.StartAsync();
        _api = new ApiFactory(_server.GetConnectionString());
    }

    public async Task DisposeAsync()
    {
        await _api.DisposeAsync();
        await _server.DisposeAsync();
    }

    [Fact]
    public async Task Healthz_answers_ok()
    {
        var response = await _api.CreateClient().GetAsync("/healthz");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("""{"status":"ok"}""", await response.Content.ReadAsStringAsync());
    }

    [Fact]
    public async Task Readyz_answers_ok_when_the_database_answers()
    {
        var response = await _api.CreateClient().GetAsync("/readyz");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("""{"status":"ok"}""", await response.Content.ReadAsStringAsync());
    }

    [Fact]
    public async Task Readyz_answers_not_ready_when_the_database_does_not()
    {
        await using var api = new ApiFactory("Host=127.0.0.1;Port=9;Database=none;Username=none;Password=none;Timeout=2");

        var response = await api.CreateClient().GetAsync("/readyz");

        await AssertProblem(response, HttpStatusCode.ServiceUnavailable, "not_ready");
    }

    [Fact]
    public async Task An_unknown_path_is_a_not_found_problem()
    {
        var response = await _api.CreateClient().GetAsync("/v1/nothing-here");

        await AssertProblem(response, HttpStatusCode.NotFound, "not_found");
    }

    [Fact]
    public async Task A_wrong_method_is_a_not_found_problem()
    {
        var response = await _api.CreateClient().PostAsync("/healthz", content: null);

        await AssertProblem(response, HttpStatusCode.MethodNotAllowed, "not_found");
    }

    [Fact]
    public async Task A_crash_is_an_internal_error_that_tells_nothing()
    {
        var response = await _api.CreateClient().GetAsync(ApiFactory.CrashPath);

        var body = await AssertProblem(response, HttpStatusCode.InternalServerError, "internal_error");
        Assert.DoesNotContain(ApiFactory.CrashMessage, body, StringComparison.Ordinal);
        Assert.DoesNotContain("InvalidOperationException", body, StringComparison.Ordinal);
    }

    private static async Task<string> AssertProblem(HttpResponseMessage response, HttpStatusCode status, string code)
    {
        Assert.Equal(status, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);

        var body = await response.Content.ReadAsStringAsync();
        using var json = JsonDocument.Parse(body);
        var problem = json.RootElement;
        Assert.Equal(code, problem.GetProperty("code").GetString());
        Assert.Equal($"https://api.thiyabi.mr/errors/{code}", problem.GetProperty("type").GetString());
        Assert.Equal((int)status, problem.GetProperty("status").GetInt32());
        Assert.False(string.IsNullOrEmpty(problem.GetProperty("title").GetString()));
        Assert.Matches("^[0-9a-f]{32}$", problem.GetProperty("traceId").GetString());
        return body;
    }

    private sealed class ApiFactory(string connectionString) : WebApplicationFactory<Program>
    {
        public const string CrashPath = "/test/crash";
        public const string CrashMessage = "secret detail of the crash";

        private static readonly string TestKey = ECDsa.Create(ECCurve.NamedCurves.nistP256).ExportECPrivateKeyPem();

        protected override void ConfigureWebHost(IWebHostBuilder builder)
        {
            builder.UseEnvironment("Production");
            builder.UseSetting("ConnectionStrings:Main", connectionString);
            builder.UseSetting("Jwt:PrivateKey", TestKey); // production refuses to start without one
            builder.ConfigureServices(services => services.AddSingleton<IStartupFilter, CrashAfterTheApi>());
        }

        // Adds a path that throws, behind the API's own pipeline, as a bug in a handler would.
        private sealed class CrashAfterTheApi : IStartupFilter
        {
            public Action<IApplicationBuilder> Configure(Action<IApplicationBuilder> next) => app =>
            {
                next(app);
                app.Map(CrashPath, crash => crash.Run(_ => throw new InvalidOperationException(CrashMessage)));
            };
        }
    }
}
