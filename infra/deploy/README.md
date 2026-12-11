# Single-VPS deployment

Everything runs with Docker Compose on one dedicated VPS (staging: OVH VPS-1 in Canada,
2 vCPU, 4 GB RAM): postgres, valkey, api, worker, web (Next.js standalone) and Caddy.
The memory limits in the compose file still fit a 1 GB host.

```
browser ──https :443──► caddy ─┬─ /v1/* /media/* /healthz /readyz ──► api:8000
                               └─ everything else ──────────────────► web:3000 ──► api:8000 (API_INTERNAL_URL)
browser ──http :80────► caddy ── 308 to https (and ACME HTTP-01 challenges)
```

- **One origin.** Web and API share `https://crispai.yeudaby.com`, so `SITE_URL` is the
  web URL, the API URL, the CORS origin and the media base (`/media`).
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

Secrets (`.env.prod`, `secrets/jwt_ed25519.pem`) are created on the server and git-ignored.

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

## Media on R2

Photos live on the server's disk (`media` volume, served at `/media`) until R2 is switched on.
Media URLs are built from storage keys, so moving only means copying the files and changing
`STORAGE_BACKEND`.

The bucket stays private and needs no custom domain (yeudaby.com's DNS isn't on Cloudflare).
Photo links stay on the site's own origin: with the s3 backend, the API answers
`/media/<key>` with a redirect to a signed link into the bucket (valid 7 days, cached by the
browser for a day), so `MEDIA_PUBLIC_BASE_URL` keeps its default `${SITE_URL}/media`. Only
finished image sizes are served this way; original uploads stay private.

1. In Cloudflare: turn on R2, create the bucket (for example `crispai-media`), and create an R2
   API token with Object Read & Write on that bucket only.
2. Add a CORS rule to the bucket so browsers can upload with the presigned URLs:

   ```json
   [
     {
       "AllowedOrigins": ["https://crispai.yeudaby.com"],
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

If the domain's DNS later moves to Cloudflare, a custom domain on the bucket (for example
`media.yeudaby.com`) adds Cloudflare's cache: connect it, set `MEDIA_PUBLIC_BASE_URL` to it and
redeploy. No code change is needed.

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
