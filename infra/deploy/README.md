# Single-VPS deployment

Everything runs with Docker Compose on one small VPS (1 vCPU, 1 GB RAM + 2 GB swap):
postgres, valkey, api, worker, web (Next.js standalone) and Caddy.

```
browser ──https :8443──► caddy ─┬─ /v1/* /media/* /healthz /readyz ──► api:8000
                                └─ everything else ──────────────────► web:3000 ──► api:8000 (API_INTERNAL_URL)
nginx (bengate, :80) ── /.well-known/acme-challenge/ ──► caddy:80   (all else: 301 to :8443)
```

- **One origin.** Web and API share `https://crispai.yeudaby.com:8443`, so `SITE_URL` is the
  web URL, the API URL, the CORS origin and the media base (`/media`).
- **Ports 80/443 belong to the bengate nginx-proxy.** Caddy publishes only 8443. Let's Encrypt
  validates over port 80, which nginx forwards to Caddy over the shared `nginx-proxy` network
  ([nginx-crispai.conf](nginx-crispai.conf)). Port 8443 must be open in the VPS firewall.
- **`APP_ENV=staging`.** Production turns on HSTS, which would send browsers to port 443.
- **Client IPs.** uvicorn trusts `X-Forwarded-*` only from the compose network `172.30.42.0/24`
  (Caddy and the web BFF), not from `*` (ADR-0008).
- **Email via Resend** (PLAN D5): SMTP to `smtp.resend.com:587` with STARTTLS, from
  `crispai@yeudaby.com`. `yeudaby.com` must be verified in the same Resend account as the key.
  Put a Resend API key with sending access in `.env.prod` as `SMTP_PASSWORD=re_...`; `deploy.sh`
  and the stack refuse to start without it. The
  free plan allows 100 emails a day: move to a paid plan before launch. To check delivery,
  `docker compose ... logs -f worker` while requesting a password reset.

## Files

| File | Purpose |
|---|---|
| `docker-compose.prod.yml` | The stack. `migrate` (alembic + reference data) and `media-init` run first |
| `Caddyfile` | TLS and path routing |
| `.env.prod.example` | Settings. `deploy.sh` copies it to `.env.prod` and fills in secrets |
| `deploy.sh` | Generates secrets on first run, starts or updates the stack, `--seed` loads demo data |
| `build-and-ship.sh` | Builds `linux/amd64` images on a dev machine and streams them over SSH |
| `nginx-crispai.conf` | Server block for the bengate nginx (`~/bengate/nginx-proxy/conf.d/`) |

Secrets (`.env.prod`, `secrets/jwt_ed25519.pem`) are created on the server and git-ignored.

## Deploy

On your machine (Docker Desktop with buildx):

```bash
infra/deploy/build-and-ship.sh bengate@51.158.119.107
```

On the VPS:

```bash
cd ~/crispai && git pull && infra/deploy/deploy.sh          # add --seed once for demo data
```

First time only, install the nginx block and reload nginx:

```bash
cp ~/crispai/infra/deploy/nginx-crispai.conf ~/bengate/nginx-proxy/conf.d/crispai.conf
docker exec nginx-proxy-nginx-1 nginx -t && docker exec nginx-proxy-nginx-1 nginx -s reload
```

## Operate

```bash
cd ~/crispai/infra/deploy
docker compose -f docker-compose.prod.yml --env-file .env.prod logs -f api worker
docker compose -f docker-compose.prod.yml --env-file .env.prod ps
```

Rollback: images are also tagged with the git SHA. Set `IMAGE_TAG=<sha>` in `.env.prod` and
run `deploy.sh` again. Migrations are backward compatible (AGENTS.md), so the previous image runs
on the newer schema.
