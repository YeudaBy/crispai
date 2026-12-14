#!/usr/bin/env bash
# Install or update monitoring on the Crispi server. Run after infra/deploy/deploy.sh.
#   infra/monitoring/install.sh           start or update the stack
#   infra/monitoring/install.sh token     create a read-only Grafana token for remote checks
#                                         (written to secrets/grafana-viewer.token, never printed)
# Secrets are generated here on first run and never leave the host.
set -euo pipefail

cd "$(dirname "$0")"
umask 077

ACTION=${1:-up}
case "$ACTION" in
  up|token) ;;
  *) echo "usage: $0 [up|token]" >&2; exit 2 ;;
esac

compose() { docker compose -f docker-compose.yml --env-file .env.monitoring "$@"; }

# Replace KEY=... in .env.monitoring, or append it.
set_env() {
  local key=$1 value=$2
  if grep -q "^${key}=" .env.monitoring; then
    sed -i "s|^${key}=.*|${key}=${value}|" .env.monitoring
  else
    printf '%s=%s\n' "$key" "$value" >> .env.monitoring
  fi
}

# ── Secrets (first run only) ──────────────────────────────────────
if [[ ! -f .env.monitoring ]]; then
  echo "Creating .env.monitoring with fresh secrets"
  cp .env.monitoring.example .env.monitoring
  set_env GRAFANA_ADMIN_PASSWORD "$(openssl rand -base64 33 | tr -d '/+=' | cut -c1-32)"
  set_env PG_MONITOR_PASSWORD "$(openssl rand -hex 32)"
fi
if grep -qE '=change-me$' .env.monitoring; then
  echo ".env.monitoring still has change-me values" >&2; exit 1
fi
# shellcheck disable=SC1091
set -a; source .env.monitoring; set +a

app_container() {
  docker ps -q --filter label=com.docker.compose.project=crispai \
    --filter "label=com.docker.compose.service=$1" | head -n1
}

if [[ "$ACTION" == token ]]; then
  [[ -n "$(compose ps -q grafana 2>/dev/null)" ]] || { echo "Grafana is not running: run $0 first" >&2; exit 1; }
  mkdir -p secrets && chmod 700 secrets
  api() { # method path [json]; admin credentials go through stdin, not argv
    printf 'user = "admin:%s"\n' "$GRAFANA_ADMIN_PASSWORD" |
      curl -fsS -K - -X "$1" -H 'Content-Type: application/json' ${3:+--data "$3"} "http://127.0.0.1:3001$2"
  }
  sa_id=$(api GET '/api/serviceaccounts/search?query=health-check' |
    python3 -c 'import json,sys; a=[s for s in json.load(sys.stdin)["serviceAccounts"] if s["name"]=="health-check"]; print(a[0]["id"] if a else "")')
  if [[ -z "$sa_id" ]]; then
    sa_id=$(api POST /api/serviceaccounts '{"name":"health-check","role":"Viewer","isDisabled":false}' |
      python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])')
  fi
  name="remote-check-$(date -u +%Y%m%d%H%M%S)"
  api POST "/api/serviceaccounts/$sa_id/tokens" "{\"name\":\"$name\"}" |
    python3 -c 'import json,sys; print(json.load(sys.stdin)["key"])' > secrets/grafana-viewer.token
  chmod 600 secrets/grafana-viewer.token
  echo "Created Viewer token $name for service account health-check."
  echo "It is in $(pwd)/secrets/grafana-viewer.token (read-only: dashboards and queries)."
  echo "Revoke it in Grafana: Administration > Service accounts > health-check."
  exit 0
fi

# ── Preflight ─────────────────────────────────────────────────────
docker network inspect crispai_crispai >/dev/null 2>&1 \
  || { echo "network crispai_crispai not found: run infra/deploy/deploy.sh first" >&2; exit 1; }
pg=$(app_container postgres)
[[ -n "$pg" ]] || { echo "the crispai postgres container is not running" >&2; exit 1; }
caddy=$(app_container caddy)
if [[ -n "$caddy" ]] && ! docker exec "$caddy" test -d /etc/caddy/conf.d; then
  echo "Caddy has no conf.d mount yet: git pull and run infra/deploy/deploy.sh first" >&2; exit 1
fi

# ── Read-only Postgres role for postgres-exporter ─────────────────
echo "Creating or updating the Postgres role crispai_monitor (pg_monitor only)"
docker exec -i "$pg" psql -q -v ON_ERROR_STOP=1 -U crispai -d crispai >/dev/null <<SQL
SET client_min_messages = warning;
SELECT 'CREATE ROLE crispai_monitor' WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'crispai_monitor')\gexec
ALTER ROLE crispai_monitor WITH LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE CONNECTION LIMIT 3 PASSWORD '${PG_MONITOR_PASSWORD}';
GRANT pg_monitor TO crispai_monitor;
SQL

# ── Grafana's public hostname (optional) ──────────────────────────
site=../deploy/conf.d/monitor.caddy
if [[ -n "${MONITOR_HOST:-}" ]]; then
  [[ "$MONITOR_HOST" =~ ^[a-z0-9.-]+$ ]] || { echo "MONITOR_HOST is not a hostname" >&2; exit 1; }
  set_env GRAFANA_ROOT_URL "https://${MONITOR_HOST}/"
  set_env GRAFANA_COOKIE_SECURE true
  sed "s/__MONITOR_HOST__/${MONITOR_HOST}/" caddy/monitor.caddy > "$site.tmp"
  chmod 644 "$site.tmp" && mv "$site.tmp" "$site"
  echo "Grafana will be served at https://${MONITOR_HOST}/"
else
  set_env GRAFANA_ROOT_URL "http://localhost:3001/"
  set_env GRAFANA_COOKIE_SECURE false
  rm -f "$site"
  echo "No MONITOR_HOST: Grafana is reachable through an SSH tunnel only (127.0.0.1:3001)"
fi
# shellcheck disable=SC1091
set -a; source .env.monitoring; set +a
if [[ -n "$caddy" ]]; then
  docker exec "$caddy" caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile
fi

# ── Google Play stats (play-stats service) ────────────────────────
# The exporter runs on the API image the app runs now. Its key file stays empty until a key is
# copied in (README "Google Play stats"); compose needs the file to exist either way.
API_IMAGE_TAG=$(grep -E '^IMAGE_TAG=' ../deploy/.env.prod 2>/dev/null | tail -n1 | cut -d= -f2- || true)
[[ -n "$API_IMAGE_TAG" ]] || { echo "IMAGE_TAG is not set in infra/deploy/.env.prod: deploy the app first" >&2; exit 1; }
export API_IMAGE_TAG
mkdir -p secrets && chmod 700 secrets
[[ -f secrets/play-stats.json ]] || : > secrets/play-stats.json
# Readable by the container's user (the bind mount keeps host permissions); the directory stays 700.
chmod 644 secrets/play-stats.json

# ── Up ────────────────────────────────────────────────────────────
compose up -d --remove-orphans

echo -n "Waiting for Grafana and Prometheus"
for _ in $(seq 1 60); do
  if curl -fsS -o /dev/null http://127.0.0.1:3001/api/health && curl -fsS -o /dev/null http://127.0.0.1:9090/-/ready; then
    ok=true; break
  fi
  echo -n .; sleep 3
done
echo
[[ "${ok:-}" == true ]] || { compose ps; compose logs --tail 30 grafana prometheus; exit 1; }

# Config files are mounted, so `up` does not notice when they change: restart Vector and reload
# Prometheus when their config differs from what was last applied.
config_hash() { cat "$@" | sha256sum | cut -c1-16; }
applied=secrets/applied-config
touch "$applied"
vector_hash=$(config_hash vector/vector.yaml)
if ! grep -qx "vector=$vector_hash" "$applied"; then
  echo "Vector config changed: restarting Vector"
  compose restart vector
fi
prom_hash=$(config_hash prometheus/prometheus.yml prometheus/rules/*.yml)
if ! grep -qx "prometheus=$prom_hash" "$applied"; then
  echo "Prometheus config changed: reloading it"
  curl -fsS -X POST -o /dev/null http://127.0.0.1:9090/-/reload ||
    { echo "Prometheus did not reload its config" >&2; exit 1; }
fi
printf 'vector=%s\nprometheus=%s\n' "$vector_hash" "$prom_hash" > "$applied"
compose ps
echo "Monitoring is up. Check it with: python3 $(pwd)/check.py"
