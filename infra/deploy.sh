#!/usr/bin/env bash
# Runs on the server, in /srv/thiyabi, sent by .github/workflows/deploy.yml after each merge into develop:
#   bash deploy.sh <api image> <web image> <https://api host>
# Migrates, starts the new copy, and waits for /readyz. If it never becomes ready, the previous images come back.
set -euo pipefail
cd "$(dirname "$0")"
api_image=$1 web_image=$2 ready_url=$3/readyz

previous_api=$(sed -n 's/^API_IMAGE=//p' images.env 2>/dev/null || true)
previous_web=$(sed -n 's/^WEB_IMAGE=//p' images.env 2>/dev/null || true)

start() {
  printf 'API_IMAGE=%s\nWEB_IMAGE=%s\n' "$1" "$2" > images.env
  docker compose --env-file .env --env-file images.env pull --quiet api web
  docker compose --env-file .env --env-file images.env up -d --wait db
  # Migrations are written to work with the old code and the new (docs/03-api.md, "Deploying").
  docker compose --env-file .env --env-file images.env run --rm --no-deps --entrypoint ./efbundle api \
    --connection "Host=db;Database=thiyabi;Username=thiyabi;Password=$(sed -n 's/^DB_PASSWORD=//p' .env)"
  docker compose --env-file .env --env-file images.env up -d --remove-orphans
}

ready() {
  for _ in $(seq 1 30); do
    if curl -fsS --max-time 5 "$ready_url" > /dev/null; then return 0; fi
    sleep 2
  done
  return 1
}

start "$api_image" "$web_image"
if ready; then
  echo "deploy: ready, $api_image"
  docker image prune -f --filter "until=168h" > /dev/null
  exit 0
fi

echo "deploy: $ready_url never answered" >&2
if [ -n "$previous_api" ]; then
  echo "deploy: back to $previous_api" >&2
  printf 'API_IMAGE=%s\nWEB_IMAGE=%s\n' "$previous_api" "$previous_web" > images.env
  docker compose --env-file .env --env-file images.env up -d
fi
exit 1
