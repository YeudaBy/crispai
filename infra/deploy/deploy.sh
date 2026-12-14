#!/usr/bin/env bash
# Start or update Crispi on this host. Run from anywhere: infra/deploy/deploy.sh [--seed]
#   --seed   load demo data (runs the seed once with APP_ENV=test; it is idempotent)
# Images crispai-api:$IMAGE_TAG and crispai-web:$IMAGE_TAG must already be loaded
# (see build-and-ship.sh). Secrets are generated here on first run and never leave the host.
set -euo pipefail

cd "$(dirname "$0")"
SEED=false
for arg in "$@"; do
  case "$arg" in
    --seed) SEED=true ;;
    *) echo "unknown argument: $arg" >&2; exit 2 ;;
  esac
done

umask 077

# ── Secrets (first run only) ──────────────────────────────────────
if [[ ! -f .env.prod ]]; then
  echo "Creating .env.prod with fresh secrets"
  sed -e "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$(openssl rand -hex 32)/" \
      -e "s/^STORAGE_LOCAL_SIGNING_KEY=.*/STORAGE_LOCAL_SIGNING_KEY=$(openssl rand -hex 32)/" \
      .env.prod.example > .env.prod
fi
if grep -qE '=change-me$' .env.prod; then
  echo ".env.prod still has change-me values" >&2; exit 1
fi

mkdir -p secrets
if [[ ! -f secrets/jwt_ed25519.pem ]]; then
  echo "Generating Ed25519 JWT signing key"
  openssl genpkey -algorithm ed25519 -out secrets/jwt_ed25519.pem
fi
# The key is bind-mounted into containers that run as a different uid; the 700 directory
# keeps other host users out.
chmod 700 secrets
chmod 644 secrets/jwt_ed25519.pem
# Android push: the Firebase service account key, put here by hand. Empty means push is off.
[[ -f secrets/firebase-admin.json ]] || : > secrets/firebase-admin.json
chmod 644 secrets/firebase-admin.json

# shellcheck disable=SC1091
set -a; source .env.prod; set +a
compose() { docker compose -f docker-compose.prod.yml --env-file .env.prod "$@"; }

# ── Preflight ─────────────────────────────────────────────────────
for image in "crispai-api:${IMAGE_TAG}" "crispai-web:${IMAGE_TAG}"; do
  docker image inspect "$image" >/dev/null 2>&1 \
    || { echo "missing image $image: run build-and-ship.sh first" >&2; exit 1; }
done

# ── Up ────────────────────────────────────────────────────────────
# migrate (alembic + reference data) and media-init run to completion before api/worker start.
compose up -d --remove-orphans
echo -n "Waiting for the API"
for _ in $(seq 1 60); do
  status=$(docker inspect -f '{{.State.Health.Status}}' "$(compose ps -q api)" 2>/dev/null || true)
  [[ "$status" == healthy ]] && break
  echo -n .; sleep 3
done
echo " ${status:-unknown}"
[[ "$status" == healthy ]] || { compose logs --tail 50 migrate api; exit 1; }

if $SEED; then
  echo "Loading demo data"
  compose run --rm --no-deps -e APP_ENV=test api python -m app.cli seed
fi

compose ps
echo "Health: $(curl -fsS --max-time 5 --resolve "${SITE_HOST}:${HTTPS_PORT}:127.0.0.1" \
  "${SITE_URL}/healthz" 2>/dev/null || echo 'not reachable yet (certificate may still be issuing)')"

# Monitoring (infra/monitoring) is its own Compose project. Where it is installed, bring it in
# line with this checkout: dashboards, Vector and Prometheus config, and the play-stats exporter
# on this API image. A failure is reported but does not fail the app deploy.
if [[ -f ../monitoring/.env.monitoring ]]; then
  if ../monitoring/install.sh > "$HOME/crispai-monitoring-refresh.log" 2>&1; then
    echo "Monitoring refreshed"
  else
    echo "Monitoring refresh failed: see ~/crispai-monitoring-refresh.log" >&2
  fi
fi
