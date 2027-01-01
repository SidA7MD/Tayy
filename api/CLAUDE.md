# API

ASP.NET Core minimal APIs on .NET 10 LTS, Entity Framework Core with Npgsql, PostgreSQL 16+ with PostGIS.

## Commands

```sh
docker compose -f ../infra/compose.dev.yaml up -d   # PostgreSQL with PostGIS
dotnet run --project src/Thiyabi.Api                   # http://localhost:5080
dotnet test
dotnet format
dotnet tool restore                                 # once: dotnet-ef, pinned in dotnet-tools.json
dotnet ef database update --project src/Thiyabi.Api    # apply the migrations to the local database
dotnet ef migrations add <Name> --project src/Thiyabi.Api --output-dir Infrastructure/Database/Migrations
```

## Layout

- `src/Thiyabi.Domain`: order flow, price calculator, ledger postings. No package references, no I/O. Test it hardest.
- `src/Thiyabi.Api/Modules/<Module>`: endpoints, requests, handlers and queries of one module, together in one folder.
- `src/Thiyabi.Api/Infrastructure`: database, Bankily, messages, push, storage, jobs.
- `tests/Thiyabi.UnitTests`, `tests/Thiyabi.IntegrationTests` (real PostgreSQL in a container, never an in-memory database).

## Conventions

- Match `docs/openapi.yaml`: path, operationId, field names, error codes. The contract test fails otherwise.
- Handlers are small static methods that return `TypedResults`. No controllers, no mediator, no repository layer over EF Core.
- Reads: `AsNoTracking()` and project straight to the response record. Writes: one transaction, with the outbox message in the same transaction.
- Business refusals return a problem with a `code` from `ErrorCodes`. Exceptions are for bugs.
- Every handler takes a `CancellationToken`. Time comes from `TimeProvider`, ids from `Guid.CreateVersion7()`.
- Reserve a slot, take a payment or post to the ledger with a single guarded SQL statement, never read-then-write.
- A calculation on money lives in `Thiyabi.Domain` and has a test that uses the numbers of order TY-2481: 4, 5 and 10 pieces give 638 for the customer, 600 for the laundry, 38 margin.
- Warnings are errors. Nullable is on.
- Lock files are on (`RestorePackagesWithLockFile`), because CI restores in locked mode.
