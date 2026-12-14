# Single-VPS deployment

Everything runs with Docker Compose on one dedicated VPS (staging: OVH VPS-1 in Canada,
2 vCPU, 4 GB RAM): postgres, valkey, api, worker, web (Next.js standalone) and Caddy.
The memory limits in the compose file add up to about 1.5 GB (the worker has 512 MB for
re-encoding step videos with ffmpeg).

```
browser ──https :443──► caddy ─┬─ /v1/* /media/* /healthz /readyz ──► api:8000
                               └─ everything else ──────────────────► web:3000 ──► api:8000 (API_INTERNAL_URL)
browser ──http :80────► caddy ── 308 to https (and ACME HTTP-01 challenges)
```

- **One origin for the app.** Web and API share `SITE_URL`, so it is the web URL, the API URL,
  the CORS origin and the media base (`/media`). The landing page and staging can sit on hosts
  of their own in front of the same stack: see [Hosts](#hosts).
- **Caddy owns ports 80 and 443.** Nothing else on the host may listen on them. Caddy gets the
  Let's Encrypt certificate itself and redirects plain HTTP. Open 80 and 443 (TCP) in the
  VPS firewall; nothing else besides SSH needs to be open.
- **`APP_ENV=staging`.** API docs stay on and HSTS stays off. Switch to `production` at launch.
- **Client IPs.** uvicorn trusts `X-Forwarded-*` only from the compose network `172.30.42.0/24`
  (Caddy and the web BFF), not from `*` (ADR-0008).
- **Email via Resend** (PLAN D5): SMTP to `smtp.resend.com:587` with STARTTLS, from
  `crispai@yeudaby.com`. `yeudaby.com` must be verified in the same Resend account as the key.
  Put a Resend API key with sending access in `.env.prod` as `SMTP_PASSWORD=re_...`; `deploy.sh`
  and the stack refuse to start without it. The
  free plan allows 100 emails a day: move to a paid plan before launch. To check delivery,
  send yourself a test (it goes straight to SMTP, no worker involved):
  `docker compose -f docker-compose.prod.yml --env-file .env.prod run --rm --no-deps api python -m app.cli send-test-email --to you@example.com`.
  For the real flow, `docker compose ... logs -f worker` while requesting a password reset.
  To put the key in `.env.prod` without it showing on screen or in shell history:
  `read -rsp "Resend key: " K && echo && sed -i "s|^SMTP_PASSWORD=.*|SMTP_PASSWORD=$K|" .env.prod && unset K`.

## Hosts

The same stack can answer on three kinds of host. All of them come from `.env.prod`, and the ones
marked optional default to nothing, so a server with just `SITE_HOST` and `SITE_URL` keeps
serving everything on one host.

| Setting | Example | What it serves |
|---|---|---|
| `SITE_HOST`, `SITE_URL` | `app.crispai.yeudaby.com` | The app: everything the Android app has, plus the API (`/v1`) and media (`/media`) |
| `LANDING_HOST` (optional) | `crispai.yeudaby.com` | The page about the project at `/`. `/about` and every other page path redirect (308) into the app at the same path, so old links keep working. `/v1`, `/media`, `/healthz` and `/readyz` still reach the API, for Android builds that call it there |
| `SITE_ALIASES` (optional) | `staging.crispai.yeudaby.com` | The same app on more hosts, space separated. Pages and `robots.txt` there say noindex. Add their origins to `CORS_ORIGINS` (comma-separated, the app's first) so uploads from those pages reach the API |

Caddy lists all of them in one site block and gets a certificate for each. The web app's proxy
(`apps/web/src/lib/hosts.ts`) tells them apart by the `Host` header. Session cookies are
host-only: signing in on the app does not sign you in on staging, and the landing page never
sees a session.

**Today** staging and the app share this one VPS, so `app.` and `staging.` reach the same
database. When production gets its own server: point `app.` and the bare domain at it with the
split settings above, and give this server `SITE_HOST=staging.crispai.yeudaby.com`,
`SITE_URL=https://staging.crispai.yeudaby.com` and no `LANDING_HOST` or `SITE_ALIASES`. That is
DNS and `.env.prod` only, plus the `SITE_URL` variable of the matching GitHub environment, since
the web image bakes `SITE_URL` in.

### Switching this server to the split layout

1. DNS: A records for `app.crispai` and `staging.crispai` → the server (done 11 Dec 2026).
2. Google sign-in: the "CrispAI web" OAuth client lists `https://app.crispai.yeudaby.com` and
   `https://staging.crispai.yeudaby.com` as authorized JavaScript origins (popup flow, no
   redirect URIs). Keep `https://crispai.yeudaby.com` until no one uses it.
3. In `.env.prod`:
   ```
   SITE_HOST=app.crispai.yeudaby.com
   SITE_URL=https://app.crispai.yeudaby.com
   LANDING_HOST=crispai.yeudaby.com
   SITE_ALIASES=staging.crispai.yeudaby.com
   CORS_ORIGINS=https://app.crispai.yeudaby.com,https://staging.crispai.yeudaby.com
   ```
4. Rebuild the web image with the new `SITE_URL` (build-and-ship.sh takes it as its second
   argument; for GitHub deploys, change the environment's `SITE_URL` variable), then run
   `deploy.sh`. Check the Caddyfile first with
   `docker compose -f docker-compose.prod.yml --env-file .env.prod run --rm --no-deps caddy caddy validate --config /etc/caddy/Caddyfile`.
5. Check: `https://crispai.yeudaby.com/` shows the about page, `https://crispai.yeudaby.com/recipes`
   redirects to `https://app.crispai.yeudaby.com/recipes`, `https://crispai.yeudaby.com/healthz`
   answers, and `https://staging.crispai.yeudaby.com/robots.txt` disallows everything.
6. With media on R2, the bucket's CORS `AllowedOrigins` needs both origins (see [Media on R2](#media-on-r2)).

## Staff accounts

Staff roles are given on the server. Run from `infra/deploy`:

```bash
docker compose -f docker-compose.prod.yml --env-file .env.prod run --rm --no-deps api \
  python -m app.cli set-role --email you@example.com --role super_admin
```

The account is signed out everywhere. After signing in again, the site's staff page asks for
an authenticator app once, then for a code on each new sign-in. If the phone is lost, run
`python -m app.cli reset-mfa --email you@example.com` the same way and set it up again.
Staging derives the key that encrypts authenticator secrets from the JWT signing key. Before
production, or before rotating the JWT key, add `MFA_ENCRYPTION_KEY` (`openssl rand -base64 32`)
to `.env.prod` and pass it through in `x-api-env`; the API refuses to start in production without it.

## Files

| File | Purpose |
|---|---|
| `docker-compose.prod.yml` | The stack. `migrate` (alembic + reference data) and `media-init` run first |
| `Caddyfile` | TLS and path routing, request metrics on `:9180` (compose network only), `import conf.d/*.caddy` |
| `conf.d/` | Extra Caddy sites written on the server (the monitoring dashboard). Not committed |
| `.env.prod.example` | Settings. `deploy.sh` copies it to `.env.prod` and fills in secrets |
| `deploy.sh` | Generates secrets on first run, starts or updates the stack, `--seed` loads demo data |
| `build-and-ship.sh` | Builds `linux/amd64` images on a dev machine and streams them over SSH |
| `remote-deploy.sh` | Server side of the GitHub deploy workflow: pull, back up, deploy, check, roll back |

Secrets (`.env.prod`, `secrets/jwt_ed25519.pem`, `secrets/firebase-admin.json`) are created on the server and git-ignored.

## Deploy

On your machine (Docker Desktop with buildx):

```bash
infra/deploy/build-and-ship.sh <user>@crispai.yeudaby.com
```

On the VPS:

```bash
cd ~/crispai && git pull && infra/deploy/deploy.sh          # add --seed once for demo data
```

A fresh server needs Docker Engine with the compose plugin, the repo cloned to `~/crispai`,
and `SMTP_PASSWORD` filled in `.env.prod` (`deploy.sh` creates the file on its first run and
stops until the `change-me` values are gone).

Moving from the older setup, where an nginx container held port 80 and Caddy served 8443: stop
that nginx, set `HTTPS_PORT=443` and `SITE_URL=https://crispai.yeudaby.com` in `.env.prod`, then
run `deploy.sh`. The web image bakes in `SITE_URL`, so rebuild it with `build-and-ship.sh` first.

## Automatic deploys

[`.github/workflows/deploy.yml`](../../.github/workflows/deploy.yml) builds the images on GitHub,
pushes them to `ghcr.io/yeudaby/crispai-api` and `crispai-web`, and runs
[`remote-deploy.sh`](remote-deploy.sh) on the server: it refuses anything but a commit on main,
backs up the database (when [backups](../backup/README.md) are installed), checks out the commit,
runs `deploy.sh`, checks the site through Caddy and rolls back on failure. It is off until the
setup below is done. Runbook: [docs/runbooks/deploy-and-rollback.md](../../docs/runbooks/deploy-and-rollback.md).

Before turning it on, the server's checkout must be on `main` (or a detached commit from main)
with no local changes; `remote-deploy.sh` refuses otherwise rather than overwrite work.

### One-time setup

1. **A deploy key, on your own machine** (not on the server, not in a chat):
   `ssh-keygen -t ed25519 -N '' -C github-deploy -f crispai-deploy`
2. **On the server**, add the public key to `~/.ssh/authorized_keys` of the user that runs the app,
   pinned to the deploy script, so the key can't open a shell:

   ```
   command="/home/ubuntu/crispai/infra/deploy/remote-deploy.sh",restrict ssh-ed25519 AAAA... github-deploy
   ```

3. **The server's host key**, from your machine: `ssh-keyscan -t ed25519 <server-ip>`.
4. **In GitHub** → Settings → Environments → `staging` (and later `production`):
   | Kind | Name | Value |
   |---|---|---|
   | Secret | `DEPLOY_HOST` | the server's IP or host name |
   | Secret | `DEPLOY_USER` | the SSH user (default `ubuntu`) |
   | Secret | `DEPLOY_SSH_KEY` | the private key file `crispai-deploy`, whole |
   | Secret | `DEPLOY_KNOWN_HOSTS` | the `ssh-keyscan` line |
   | Variable | `SITE_URL` | `https://crispai.yeudaby.com` (the web image bakes it in) |

   For `production`, also tick *Required reviewers* and add yourself, so a production deploy waits
   for your approval.
5. Run it once by hand: Actions → Deploy → Run workflow → `staging`.
6. To deploy staging after every green CI on main: Settings → Secrets and variables → Actions →
   Variables → `AUTO_DEPLOY_STAGING` = `true`. Delete the variable to stop.

The images are pulled with the job's own short-lived token, sent over the SSH connection's input;
nothing for the registry is stored on the server. The deploy key can be revoked by deleting its
line in `authorized_keys`.

## Media on R2

Photos live on the server's disk (`media` volume, served at `/media`) until R2 is switched on.
Media URLs are built from storage keys, so moving only means copying the files and changing
`STORAGE_BACKEND`.

The bucket stays private and needs no custom domain.
Photo links stay on the site's own origin: with the s3 backend, the API answers
`/media/<key>` with a redirect to a signed link into the bucket (valid 7 days, cached by the
browser for a day), so `MEDIA_PUBLIC_BASE_URL` keeps its default `${SITE_URL}/media`. Only
finished image sizes are served this way; original uploads stay private.

1. In Cloudflare: turn on R2, create the private bucket (staging uses `crispi-media`), and create
   an R2 API token with Object Read & Write on that bucket only.
2. Add a CORS rule to the bucket so browsers can upload with the presigned URLs:

   ```json
   [
     {
       "AllowedOrigins": ["https://app.crispai.yeudaby.com", "https://staging.crispai.yeudaby.com", "https://crispai.yeudaby.com"],
       "AllowedMethods": ["PUT"],
       "AllowedHeaders": ["Content-Type"],
       "MaxAgeSeconds": 3600
     }
   ]
   ```

3. In `.env.prod` on the server, set `STORAGE_BACKEND=s3`, `S3_BUCKET`, `S3_ENDPOINT_URL`
   (`https://<account-id>.r2.cloudflarestorage.com`), `S3_ACCESS_KEY_ID` and
   `S3_SECRET_ACCESS_KEY`. The keys stay in that file only.
4. Copy the existing photos, first as a dry run:

   ```bash
   docker compose -f docker-compose.prod.yml --env-file .env.prod run --rm api \
     python -m app.cli media-copy-to-storage --from /data/media --dry-run
   docker compose -f docker-compose.prod.yml --env-file .env.prod run --rm api \
     python -m app.cli media-copy-to-storage --from /data/media
   ```

5. Run `deploy.sh`. New uploads go straight to R2. Run the copy once more to pick up anything
   uploaded in between (files already there are skipped). Keep the `media` volume until the
   site has run on R2 for a while.
6. In Grafana, the *Media storage* row of *Crispi overview* should show `s3 crispi-media`, the
   number of objects and their size within 15 minutes.

If the domain's DNS later moves to Cloudflare, a custom domain on the bucket (for example
`media.yeudaby.com`) adds Cloudflare's cache: connect it, set `MEDIA_PUBLIC_BASE_URL` to it and
redeploy. No code change is needed.

## Push notifications

Push is off until its key is in `.env.prod`; the site and the app hide the push switches while it
is off. Email notifications and announcements need nothing extra (they use the Resend setup).

**Web push (browsers).** On the server, in the repo checkout:

```bash
docker compose -f docker-compose.prod.yml --env-file .env.prod run --rm api \
  python -m app.cli generate-vapid-key
```

Copy the `WEB_PUSH_VAPID_PRIVATE_KEY=...` line into `.env.prod` and redeploy. Keep the key: a new
one makes every browser subscribe again.

**Android push (Firebase Cloud Messaging).**

1. In the Firebase console, create a project (or add Firebase to the Google Cloud project that
   holds the Google sign-in client), then add an Android app with package `com.yeudaby.crispai`.
2. Project settings > Service accounts > Generate new private key. Put the file on the server as
   `infra/deploy/secrets/firebase-admin.json` with `chmod 644` (the container user must read it;
   the `secrets` folder is 700), then redeploy and delete any other copy. `deploy.sh` leaves an
   empty file there until then, which keeps Android push off. (`FCM_SERVICE_ACCOUNT_JSON` in
   `.env.prod`, the JSON on one line, still works and wins over the file.)
3. For the app, download `google-services.json` from Project settings > Your apps (Android) and
   save its contents as the `ANDROID_GOOGLE_SERVICES_JSON` secret of the `play-store` GitHub
   environment. The release build reads the four client values from it and passes them in as
   `--dart-define`s; the file itself is never committed. Builds without it simply have no push.

## Operate

```bash
cd ~/crispai/infra/deploy
docker compose -f docker-compose.prod.yml --env-file .env.prod logs -f api worker
docker compose -f docker-compose.prod.yml --env-file .env.prod ps
```

Monitoring, logs and alerts run next to the app as their own Compose project: see
[`infra/monitoring`](../monitoring/README.md). `python3 ~/crispai/infra/monitoring/check.py` prints a health report.

Rollback: images are also tagged with the git SHA. Set `IMAGE_TAG=<sha>` in `.env.prod` and
run `deploy.sh` again. Migrations are backward compatible (AGENTS.md), so the previous image runs
on the newer schema.
