# Thiyabi

Laundry pickup and next-day delivery in Nouakchott: customer, driver and laundry apps in Flutter, an admin in React, one API in .NET 10 with PostgreSQL.

## Start

```sh
git config core.hooksPath .githooks                  # once per clone
scripts/seed-dev.sh                                  # database from the migrations, with the orders from the designs
cd api && dotnet run --project src/Thiyabi.Api          # http://localhost:5080
cd web && npm ci && npm run gen && npm run dev       # http://localhost:5173
cd mobile && flutter pub get                         # then see mobile/CLAUDE.md
```

`scripts/seed-dev.sh` erases your local database each time. If port 5432 is taken on your computer, choose another one for the database and tell the API:

```sh
export THIYABI_DB_PORT=55432
export ConnectionStrings__Main="Host=localhost;Port=55432;Database=thiyabi;Username=thiyabi;Password=thiyabi"
```

## Read first

| File | What it holds |
| --- | --- |
| `docs/01-start-here.md` | What Thiyabi is, and what to decide before coding |
| `docs/02-product.md` | Order states, rules, roles, colors, words |
| `docs/03-api.md`, `docs/openapi.yaml`, `docs/schema.sql` | The API, its contract, its database |
| `docs/04-web.md` | The admin |
| `docs/05-mobile.md` | The three apps |
| `docs/06-github.md` | How work moves from an issue to the stores |
| `docs/07-phases.md`, `docs/backlog.json` | What to build, in which order |
| `docs/08-launch.md` | Payments, codes, stores, law, costs |
| `docs/09-handover.md` | What is done, what was decided on the way, what comes next |
| `CLAUDE.md` | Rules for Claude Code |
