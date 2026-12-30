# Tayy

Laundry pickup and next-day delivery in Nouakchott: customer, driver and laundry apps in Flutter, an admin in React, one API in .NET 10 with PostgreSQL.

## Start

```sh
git config core.hooksPath .githooks                  # once per clone
docker compose -f infra/compose.dev.yaml up -d       # database
cd web && npm ci && npm run gen && npm run dev       # http://localhost:5173
```

`web/` already runs. The projects in `api/` and `mobile/` are created in phase 1, with the commands under “Create it” in `docs/03-api.md` and `docs/05-mobile.md`.

## Read first

| File | What it holds |
| --- | --- |
| `docs/01-start-here.md` | What Tayy is, and what to decide before coding |
| `docs/02-product.md` | Order states, rules, roles, colors, words |
| `docs/03-api.md`, `docs/openapi.yaml`, `docs/schema.sql` | The API, its contract, its database |
| `docs/04-web.md` | The admin |
| `docs/05-mobile.md` | The three apps |
| `docs/06-github.md` | How work moves from an issue to the stores |
| `docs/07-phases.md`, `docs/backlog.json` | What to build, in which order |
| `docs/08-launch.md` | Payments, codes, stores, law, costs |
| `CLAUDE.md` | Rules for Claude Code |
