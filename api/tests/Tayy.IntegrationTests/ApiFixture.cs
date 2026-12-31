using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Tayy.Api.Infrastructure.Database;
using Testcontainers.PostgreSql;

namespace Tayy.IntegrationTests;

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
        });
    }

    public async Task DisposeAsync()
    {
        await Api.DisposeAsync();
        await _server.DisposeAsync();
    }

    public TayyDb NewDb() => new(new DbContextOptionsBuilder<TayyDb>()
        .UseNpgsql(ConnectionString, npgsql => npgsql.UseNetTopologySuite()).Options);

    /// <summary>A service of the running API, in its own scope.</summary>
    public (T Service, IServiceScope Scope) Resolve<T>()
        where T : notnull
    {
        var scope = Api.Services.CreateScope();
        return (scope.ServiceProvider.GetRequiredService<T>(), scope);
    }
}
