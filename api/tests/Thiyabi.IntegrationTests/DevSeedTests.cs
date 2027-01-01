using Microsoft.EntityFrameworkCore;
using Npgsql;
using Testcontainers.PostgreSql;
using Thiyabi.Api.Infrastructure.Database;

namespace Thiyabi.IntegrationTests;

// infra/seed/dev.sql must keep loading on top of the latest migration.
public sealed class DevSeedTests : IAsyncLifetime
{
    private readonly PostgreSqlContainer _server = new PostgreSqlBuilder("postgis/postgis:17-3.5").Build();

    public Task InitializeAsync() => _server.StartAsync();

    public Task DisposeAsync() => _server.DisposeAsync().AsTask();

    [Fact]
    public async Task Seed_loads_on_the_latest_migration_with_the_numbers_of_TY_2481()
    {
        var connectionString = new NpgsqlConnectionStringBuilder(_server.GetConnectionString()) { Database = "seeded" }.ConnectionString;
        await using (var admin = new NpgsqlConnection(_server.GetConnectionString()))
        {
            await admin.OpenAsync();
            await using var create = new NpgsqlCommand("create database seeded", admin);
            await create.ExecuteNonQueryAsync();
        }

        await using (var db = new ThiyabiDb(new DbContextOptionsBuilder<ThiyabiDb>()
            .UseNpgsql(connectionString, npgsql => npgsql.UseNetTopologySuite()).Options))
        {
            await db.Database.MigrateAsync();
        }

        // The seed uses psql commands, so psql inside the container runs it.
        await _server.CopyAsync(await File.ReadAllBytesAsync(RepositoryFile("infra", "seed", "dev.sql")), "/tmp/dev.sql");
        var result = await _server.ExecAsync(["psql", "--username", "postgres", "--dbname", "seeded", "--quiet", "--file", "/tmp/dev.sql"]);
        Assert.True(result.ExitCode == 0, result.Stderr);
        Assert.DoesNotContain("ERROR", result.Stderr);

        await using var connection = new NpgsqlConnection(connectionString);
        await connection.OpenAsync();
        await using var query = new NpgsqlCommand(
            "select items_total, laundry_cost, total from orders where code = 'TY-2481'", connection);
        await using var row = await query.ExecuteReaderAsync();
        Assert.True(await row.ReadAsync());
        Assert.Equal((638, 600, 638), (row.GetInt32(0), row.GetInt32(1), row.GetInt32(2)));
    }

    private static string RepositoryFile(params string[] parts)
    {
        for (var dir = new DirectoryInfo(AppContext.BaseDirectory); dir is not null; dir = dir.Parent)
        {
            var path = Path.Combine([dir.FullName, .. parts]);
            if (File.Exists(path))
            {
                return path;
            }
        }

        throw new FileNotFoundException($"{Path.Combine(parts)} not found above the test folder.");
    }
}
