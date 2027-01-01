using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using Npgsql;
using Testcontainers.PostgreSql;
using Thiyabi.Api.Infrastructure.Database;

namespace Thiyabi.IntegrationTests;

// docs/schema.sql is the tested target of the first migration. Later migrations are the truth,
// so this test stops at InitialCreate and stays valid when they are added.
public sealed class FirstMigrationTests : IAsyncLifetime
{
    private const string FirstMigration = "20261231012455_InitialCreate";

    // The same image as infra/compose.dev.yaml.
    private readonly PostgreSqlContainer _server = new PostgreSqlBuilder("postgis/postgis:17-3.5").Build();

    public Task InitializeAsync() => _server.StartAsync();

    public Task DisposeAsync() => _server.DisposeAsync().AsTask();

    [Fact]
    public async Task First_migration_builds_exactly_the_schema_in_docs()
    {
        await CreateDatabase("from_migration");
        await CreateDatabase("from_schema_sql");

        await using (var db = Context("from_migration"))
        {
            await db.GetService<IMigrator>().MigrateAsync(FirstMigration);
        }

        await using (var connection = new NpgsqlConnection(ConnectionString("from_schema_sql")))
        {
            await connection.OpenAsync();
            await using var command = new NpgsqlCommand(await File.ReadAllTextAsync(SchemaSql()), connection);
            await command.ExecuteNonQueryAsync();
        }

        Assert.Equal(await Dump("from_schema_sql"), await Dump("from_migration"));
    }

    [Fact]
    public async Task Model_has_no_change_missing_from_the_migrations()
    {
        await using var db = Context("postgres");
        Assert.False(db.Database.HasPendingModelChanges());
    }

    private string ConnectionString(string database) =>
        new NpgsqlConnectionStringBuilder(_server.GetConnectionString()) { Database = database }.ConnectionString;

    private ThiyabiDb Context(string database) => new(new DbContextOptionsBuilder<ThiyabiDb>()
        .UseNpgsql(ConnectionString(database), npgsql => npgsql.UseNetTopologySuite())
        .Options);

    // A plain "create database" copies template1, without the extras the image adds to its own database.
    private async Task CreateDatabase(string name)
    {
        await using var connection = new NpgsqlConnection(ConnectionString("postgres"));
        await connection.OpenAsync();
        await using var command = new NpgsqlCommand($"create database {name}", connection);
        await command.ExecuteNonQueryAsync();
    }

    private async Task<string> Dump(string database)
    {
        var result = await _server.ExecAsync([
            "pg_dump", "--username", "postgres", "--dbname", database,
            "--schema-only", "--no-owner", "--no-privileges",
            "--exclude-table", "\"__EFMigrationsHistory\"",
        ]);
        Assert.True(result.ExitCode == 0, result.Stderr);

        // Comments, blank lines and pg_dump's per-run \restrict key say nothing about the schema.
        var lines = result.Stdout.Split('\n')
            .Where(line => line.Length > 0 && !line.StartsWith("--") && !line.StartsWith('\\'));
        return string.Join('\n', lines);
    }

    private static string SchemaSql()
    {
        for (var dir = new DirectoryInfo(AppContext.BaseDirectory); dir is not null; dir = dir.Parent)
        {
            var path = Path.Combine(dir.FullName, "docs", "schema.sql");
            if (File.Exists(path))
            {
                return path;
            }
        }

        throw new FileNotFoundException("docs/schema.sql not found above the test folder.");
    }
}
