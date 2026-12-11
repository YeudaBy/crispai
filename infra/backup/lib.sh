# Shared helpers for backup.sh and restore.sh. Sourced, not run.
# shellcheck shell=bash

# Read infra/backup/.env.backup and fill in defaults.
load_settings() {
  local here=$1
  BACKUP_HOME=$here
  DEPLOY_DIR=$(cd "$here/../deploy" && pwd)
  ENV_FILE=${BACKUP_ENV_FILE:-$here/.env.backup}
  if [[ -f "$ENV_FILE" ]]; then
    set -a
    # shellcheck disable=SC1090
    source "$ENV_FILE"
    set +a
  fi
  BACKUP_DIR=${BACKUP_DIR:-$HOME/crispai-backups}
  BACKUP_PASSPHRASE_FILE=${BACKUP_PASSPHRASE_FILE:-$here/secrets/passphrase}
  BACKUP_METRICS_DIR=${BACKUP_METRICS_DIR:-/var/lib/node_exporter/textfile}
  MEDIA_VOLUME=${MEDIA_VOLUME:-crispai_media}
  umask 077
  mkdir -p "$BACKUP_DIR"
}

app_container() {
  docker ps -q --filter label=com.docker.compose.project=crispai \
    --filter "label=com.docker.compose.service=$1" | head -n1
}

# Run a Postgres client command inside the running postgres container (same major version as the
# server). BACKUP_PG_EXEC replaces that, e.g. "env" to use local client tools in tests.
pg_run() {
  if [[ -n "${BACKUP_PG_EXEC:-}" ]]; then
    # shellcheck disable=SC2086
    $BACKUP_PG_EXEC "$@"
    return
  fi
  local pg
  pg=$(app_container postgres)
  [[ -n "$pg" ]] || { echo "the crispai postgres container is not running" >&2; return 1; }
  docker exec -i "$pg" "$@"
}

# The image the running API uses; it has Python and boto3 for offsite.py.
api_image() {
  local api
  api=$(app_container api)
  [[ -n "$api" ]] || { echo "the crispai api container is not running" >&2; return 1; }
  docker inspect -f '{{.Config.Image}}' "$api"
}

storage_backend() {
  local value
  value=$(grep -E '^STORAGE_BACKEND=' "$DEPLOY_DIR/.env.prod" 2>/dev/null | tail -n1 | cut -d= -f2- || true)
  echo "${value:-local}"
}

offsite_enabled() { [[ -n "${BACKUP_S3_BUCKET:-}" ]]; }

# offsite.py inside the API image, with BACKUP_DIR mounted at /backups.
offsite() {
  if [[ -n "${BACKUP_OFFSITE_CMD:-}" ]]; then
    # shellcheck disable=SC2086
    $BACKUP_OFFSITE_CMD "$@"
    return
  fi
  docker run --rm --user "$(id -u):$(id -g)" \
    -e BACKUP_S3_BUCKET -e BACKUP_S3_ENDPOINT_URL -e BACKUP_S3_REGION \
    -e BACKUP_S3_ACCESS_KEY_ID -e BACKUP_S3_SECRET_ACCESS_KEY \
    -e BACKUP_KEEP_DAILY_DAYS -e BACKUP_KEEP_WEEKLY -e BACKUP_KEEP_MONTHLY -e BACKUP_KEEP_MEDIA \
    -v "$BACKUP_DIR:/backups" -v "$BACKUP_HOME/offsite.py:/opt/backup/offsite.py:ro" \
    --entrypoint python "$(api_image)" /opt/backup/offsite.py "$@"
}

# Write one gauge for node-exporter's textfile collector (read by infra/monitoring when enabled).
# Skipped quietly when the directory is not there.
metric() {
  local name=$1 value=$2 file
  [[ -d "$BACKUP_METRICS_DIR" && -w "$BACKUP_METRICS_DIR" ]] || return 0
  file="$BACKUP_METRICS_DIR/crispai_backup.prom"
  touch "$file"
  { grep -v "^$name " "$file" || true; echo "$name $value"; } > "$file.tmp"
  chmod 644 "$file.tmp"
  mv "$file.tmp" "$file"
}
