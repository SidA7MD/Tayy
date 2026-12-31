#!/usr/bin/env bash
# Rebuilds your local database from the migrations and loads the orders shown in the designs.
# It erases the local "tayy" database first. It only ever talks to the compose container.
# Needs: Docker running, the .NET SDK. Usage: scripts/seed-dev.sh
set -euo pipefail
cd "$(dirname "$0")/.."
compose=(docker compose -f infra/compose.dev.yaml)
psql() { "${compose[@]}" exec -T db psql -U tayy -v ON_ERROR_STOP=1 -q "$@"; }

echo "1/4 start the database"
"${compose[@]}" up -d --wait db >/dev/null

echo "2/4 erase the local database"
psql -d postgres -c 'set client_min_messages = warning' -c 'drop database if exists tayy with (force)' -c 'create database tayy'

echo "3/4 apply the migrations"
script=src/Tayy.Api/obj/migrations.sql   # under api/, ignored by git
(cd api && dotnet tool restore >/dev/null && dotnet ef migrations script --idempotent --project src/Tayy.Api --output "$script" >/dev/null)
psql -d tayy <"api/$script" >/dev/null

echo "4/4 load the design data"
psql -d tayy <infra/seed/dev.sql
psql -d tayy -tA -F ' ' -c "select count(*) || ' orders:', string_agg(code || ' ' || status, ', ' order by number) from orders"
