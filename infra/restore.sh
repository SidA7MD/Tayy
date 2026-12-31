#!/bin/sh
# The restore drill (docs/03-api.md, "Backups"): a backup you never restored is a hope.
# Run on the server, in /srv/tayy:   sh restore.sh                 the latest backup
#                                    sh restore.sh tayy-2027...enc  a chosen one
# It restores into a scratch database "tayy_restore", never into "tayy", then reads the counts and ten orders.
set -eu
cd "$(dirname "$0")"

file=${1:-$(docker compose --env-file .env --env-file images.env exec -T backup sh -c 'ls -1t /backups/tayy-*.dump.enc | head -1' | xargs basename)}
echo "restoring $file into tayy_restore"

docker compose --env-file .env --env-file images.env exec -T backup psql -q -d postgres -c 'drop database if exists tayy_restore' -c 'create database tayy_restore'
docker compose --env-file .env --env-file images.env exec -T backup sh -c "openssl enc -d -aes-256-cbc -pbkdf2 -iter 600000 -pass env:BACKUP_PASSPHRASE < /backups/$file \
  | pg_restore --no-owner --dbname=tayy_restore"

docker compose --env-file .env --env-file images.env exec -T backup psql -d tayy_restore -c "
  select (select count(*) from users) as users, (select count(*) from orders) as orders,
         (select count(*) from ledger_entries) as ledger_entries"
docker compose --env-file .env --env-file images.env exec -T backup psql -d tayy_restore -c "
  select code, status, total, placed_at from orders order by placed_at desc limit 10"
echo "Compare with the live database, then: docker compose --env-file .env --env-file images.env exec backup psql -d postgres -c 'drop database tayy_restore'"
