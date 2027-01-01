#!/bin/sh
# Runs in the "backup" service of compose.server.yaml. Every night at 02:00 UTC (02:00 in Nouakchott):
# a full copy in pg_dump's custom format, encrypted with BACKUP_PASSPHRASE, kept 30 days in the backups volume.
# Restore it with infra/restore.sh. Copying it to another country comes with production (phase 8).
set -eu

backup_now() {
  name="thiyabi-$(date -u +%Y%m%d-%H%M%S).dump.enc"
  pg_dump --format=custom --no-owner \
    | openssl enc -aes-256-cbc -pbkdf2 -iter 600000 -salt -pass env:BACKUP_PASSPHRASE \
    > "/backups/$name.part"
  mv "/backups/$name.part" "/backups/$name"
  find /backups -name 'thiyabi-*.dump.enc' -mtime +30 -delete
  echo "backup: $name ($(wc -c < "/backups/$name") bytes)"
}

if [ "${1:-}" = "now" ]; then
  backup_now
  exit 0
fi

while true; do
  now=$(date -u +%s)
  next=$(date -u -d "tomorrow 02:00" +%s)
  [ "$(date -u +%H)" -lt 2 ] && next=$(date -u -d "today 02:00" +%s)
  sleep $((next - now))
  backup_now || echo "backup: FAILED"
done
