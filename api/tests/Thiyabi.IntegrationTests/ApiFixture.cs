using System.Net;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Npgsql;
using Testcontainers.PostgreSql;
using Thiyabi.Api.Infrastructure.Database;

namespace Thiyabi.IntegrationTests;

/// <summary>
/// The API in memory, on a PostGIS that has the latest migration and infra/seed/dev.sql.
/// Share it with IClassFixture; tests that change data should use their own rows.
/// </summary>
public sealed class ApiFixture : IAsyncLifetime
{
    public static readonly Guid Mariem = Guid.Parse("01970000-0000-7000-8000-000000000031");
    public static readonly Guid Cheikh = Guid.Parse("01970000-0000-7000-8000-000000000032");
    public static readonly Guid SidiBrahim = Guid.Parse("01970000-0000-7000-8000-000000000011");

    private readonly PostgreSqlContainer _server = new PostgreSqlBuilder("postgis/postgis:17-3.5").Build();

    public WebApplicationFactory<Program> Api { get; private set; } = null!;

    public string ConnectionString => _server.GetConnectionString();

    public async Task InitializeAsync()
    {
        await _server.StartAsync();
        await using (var db = NewDb())
        {
            await db.Database.MigrateAsync();

            // This pool met the database before the migration created citext and PostGIS types: learn them now.
            await db.Database.OpenConnectionAsync();
            await ((NpgsqlConnection)db.Database.GetDbConnection()).ReloadTypesAsync();
        }

        await _server.CopyAsync(await File.ReadAllBytesAsync(ContractTests.RepositoryFile("infra", "seed", "dev.sql")), "/tmp/dev.sql");
        var seeded = await _server.ExecAsync(["psql", "--username", "postgres", "--dbname", "postgres", "--quiet", "--file", "/tmp/dev.sql"]);
        if (seeded.ExitCode != 0 || seeded.Stderr.Contains("ERROR", StringComparison.Ordinal))
        {
            throw new InvalidOperationException(seeded.Stderr);
        }

        Api = new WebApplicationFactory<Program>().WithWebHostBuilder(host =>
        {
            host.UseEnvironment("Testing");
            host.UseSetting("ConnectionStrings:Main", ConnectionString);
            host.UseSetting("Verify:Mode", "fixed");
            host.UseSetting("Bankily:Mode", "fake");
            host.ConfigureServices(services => services.AddSingleton<IStartupFilter, TestAddress>());
        });
    }

    public async Task DisposeAsync()
    {
        await Api.DisposeAsync();
        await _server.DisposeAsync();
    }

    public ThiyabiDb NewDb() => new(new DbContextOptionsBuilder<ThiyabiDb>()
        .UseNpgsql(ConnectionString, npgsql => npgsql.UseNetTopologySuite()).Options);

    /// <summary>Tests choose the caller's address with this header, to test the limits per address.</summary>
    public const string AddressHeader = "X-Test-Address";

    /// <summary>A service of the running API, in its own scope.</summary>
    public (T Service, IServiceScope Scope) Resolve<T>()
        where T : notnull
    {
        var scope = Api.Services.CreateScope();
        return (scope.ServiceProvider.GetRequiredService<T>(), scope);
    }

    private sealed class TestAddress : IStartupFilter
    {
        public Action<IApplicationBuilder> Configure(Action<IApplicationBuilder> next) => app =>
        {
            app.Use((context, nextMiddleware) =>
            {
                if (IPAddress.TryParse(context.Request.Headers[AddressHeader], out var address))
                {
                    context.Connection.RemoteIpAddress = address;
                }

                return nextMiddleware(context);
            });
            next(app);
        };
    }
}
