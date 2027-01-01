# Servers

`compose.dev.yaml` is your computer. Everything else here runs staging, and later production, on one server:
PostgreSQL with PostGIS, the API, Caddy with the admin, and the nightly backup.

| File | What it does |
| --- | --- |
| `compose.server.yaml` | The five services. Copied to `/srv/thiyabi/compose.yaml` by each deploy |
| `Caddyfile` | HTTPS, the API address, the admin and its `/v1`. Built into the admin image |
| `deploy.sh` | Migrates, starts the new images, waits for `/readyz`, goes back if it never answers |
| `backup.sh` | Every night at 02:00: an encrypted full copy, kept 30 days |
| `restore.sh` | The restore drill, into a scratch database |
| `seed/dev.sql` | Design data for your computer only. Never on a server |

## Set up staging once

1. **Rent a server.** Ubuntu 24.04, 4 GB of memory, about 20 dollars a month (docs/01-start-here.md). Install Docker:
   `curl -fsSL https://get.docker.com | sh`, then `sudo usermod -aG docker deploy` for a user named `deploy`.
2. **Point two names at it** (A records): `api.staging.thiyabi.mr` and `admin.staging.thiyabi.mr`, or the same under your domain.
3. **Prepare the folder** as `deploy`: `sudo mkdir -p /srv/thiyabi && sudo chown deploy /srv/thiyabi`, then write `/srv/thiyabi/.env`
   (readable by `deploy` only, `chmod 600`):

   ```sh
   ASPNETCORE_ENVIRONMENT=Staging
   API_HOST=api.staging.thiyabi.mr
   ADMIN_HOST=admin.staging.thiyabi.mr
   DB_PASSWORD=...            # openssl rand -base64 32
   BACKUP_PASSPHRASE=...      # openssl rand -base64 32, and keep a copy off the server
   Jwt__PrivateKey="-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----"
   Verify__ApiKey=...         # ChinqIT, with WhatsApp switched on for the key
   Terms__Version=2026-12
   ```

   Make the JWT key with `openssl ecparam -name prime256v1 -genkey -noout | openssl pkcs8 -topk8 -nocrypt`.
   Until ChinqIT is ready you may add `Verify__Mode=fixed`: every code is then `0000`, so anyone can sign in as
   any phone. Staging holds invented data only, and production refuses that mode.
4. **Let the server read the images.** On GitHub, open Packages, choose `thiyabi-api` and `thiyabi-web`, and make them
   public, or run `docker login ghcr.io` on the server with a token that can read packages.
5. **Let GitHub reach the server.** Make a key for deploys only: `ssh-keygen -t ed25519 -f thiyabi-deploy -N ''`, add
   `thiyabi-deploy.pub` to `~deploy/.ssh/authorized_keys`, then in the repository settings:
   - Variables: `STAGING_HOST` (the server's address), `STAGING_USER` (`deploy`), `STAGING_API_HOST` (`api.staging.thiyabi.mr`).
   - Environment `staging`, secrets: `STAGING_SSH_KEY` (the private key file) and `STAGING_KNOWN_HOSTS`
     (the output of `ssh-keyscan <server>`).
6. **Deploy.** Merge into `develop`, or run the `deploy` workflow by hand. It sends the files, migrates, starts, and
   waits for `https://api.staging.thiyabi.mr/readyz`.
7. **Create the owner.** `docker compose --env-file .env --env-file images.env run --rm api admin set --email owner@... --name "..." --role owner`,
   type the password, and add the link it prints to your authenticator app.

## Test builds on phones once

One click on GitHub (Actions, `apps`, Run workflow) builds the staging app and sends it to Google Play's internal track.
It needs staging above, and this, once:

1. **Google Play account** (docs/08-launch.md). Create an app with the id `mr.thiyabi.customer.staging`, and later one with `mr.thiyabi.driver.staging`, and add the emails of
   your testers in Testing, Internal testing.
2. **Upload key.** On your computer, with the `keytool` of Android Studio (`jbr/bin`):
   `keytool -genkeypair -keystore thiyabi-upload.jks -alias upload -keyalg RSA -keysize 4096 -validity 10000`.
   Keep the file and its password in your password manager. Never put them in this folder.
3. **Environment `staging` on GitHub**, two secrets: `ANDROID_UPLOAD_KEY` (the output of `base64 -w0 thiyabi-upload.jks`) and
   `ANDROID_UPLOAD_KEY_PASSWORD`.
4. **First build.** Run the workflow, download the file from its page, and upload it by hand in Google Play: Google asks for
   that the first time.
5. **Then by itself.** In Google Cloud, create a service account with the Google Play Android Developer API, invite its email in
   the Play Console with the right to release to testing tracks, and store its JSON key as the secret `PLAY_SERVICE_ACCOUNT`.

## Backups and the drill

- `docker compose exec backup sh /backup.sh now` makes a copy at once.
- `sh restore.sh` restores the latest copy into `thiyabi_restore` and prints the counts and ten orders.
- Do the drill every month (docs/03-api.md). Task 1.8 is done when last night's copy was restored this way.
- Still to come with production (phase 8): the change log every minute and a copy in another country, so a lost
  server loses at most five minutes.
