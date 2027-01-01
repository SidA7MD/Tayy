using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Thiyabi.Api.Infrastructure.Database.Migrations;

/// <summary>
/// Creates the whole schema by running 20261231012455_InitialCreate.sql, a copy of docs/schema.sql.
/// EF Core cannot express its triggers, checks and partial indexes, so the SQL is the source;
/// the designer file still holds the model, so the next migration is computed from it.
/// </summary>
public partial class InitialCreate : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        var type = typeof(InitialCreate);
        var name = $"{type.Namespace}.20261231012455_InitialCreate.sql";
        using var stream = type.Assembly.GetManifestResourceStream(name)
            ?? throw new InvalidOperationException($"Embedded resource {name} is missing.");
        using var reader = new StreamReader(stream);
        migrationBuilder.Sql(reader.ReadToEnd());
    }

    protected override void Down(MigrationBuilder migrationBuilder) =>
        throw new NotSupportedException("The first migration cannot be undone. Drop the database instead.");
}
