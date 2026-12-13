#!/usr/bin/env bash
# shellcheck source-path=SCRIPTDIR
# Restore CrispAI's database from a backup.
#
#   infra/backup/restore.sh list                  backups here and in the bucket
#   infra/backup/restore.sh drill [backup]        restore into a scratch database, check it, drop it.
#                                                 Live data is not touched. Runs monthly (install.sh).
#   infra/backup/restore.sh live <backup> --replace-live-data
#                                                 replace the live database. Takes a safety dump
#                                                 first and stops the app while it restores.
#
# <backup> is a file path, a bucket key (db/2026/12/crispai-db-...dump.gpg), or nothing for the
# newest one (from the bucket when it is set up, else from this server).
set -Eeuo pipefail
shopt -s inherit_errexit

main() {
  local here action=${1:-}
  here=$(cd "$(dirname "$0")" && pwd)
  # shellcheck source=lib.sh
  source "$here/lib.sh"
  load_settings "$here"
  WORK="$BACKUP_DIR/restore"
  mkdir -p "$WORK"
  trap 'rm -f "$WORK"/*' EXIT

  case "$action" in
    list) list ;;
    drill) drill "${2:-}" ;;
    live)
      [[ -n "${2:-}" && "${3:-}" == --replace-live-data ]] || {
        echo "usage: $0 live <backup> --replace-live-data" >&2; exit 2; }
      live "$2"
      ;;
    *) sed -n '2,13p' "$0" >&2; exit 2 ;;
  esac
}

list() {
  echo "On this server ($BACKUP_DIR):"
  find "$BACKUP_DIR" -maxdepth 1 -type f -name 'crispai-*' -printf '  %f\t%s\n' | sort
  if offsite_enabled; then
    echo "In the bucket ($BACKUP_S3_BUCKET):"
    offsite list | sed 's/^/  /'
  fi
}

# Resolve <backup> to a readable plain dump in $WORK and print its path.
obtain() {
  local spec=$1 file
  if [[ -z "$spec" ]]; then
    if offsite_enabled; then
      spec=latest:db/
    else
      file=$(find "$BACKUP_DIR" -maxdepth 1 -type f -name 'crispai-db-*' | sort | tail -n1)
      [[ -n "$file" ]] || { echo "no local backups in $BACKUP_DIR" >&2; return 1; }
    fi
  elif [[ -f "$spec" ]]; then
    file=$(cd "$(dirname "$spec")" && pwd)/$(basename "$spec")
  fi
  if [[ -z "${file:-}" ]]; then
    offsite_enabled || { echo "$spec is not a file and no bucket is set up" >&2; return 1; }
    echo "Fetching $spec from the bucket" >&2
    file=$WORK/$(basename "$(offsite fetch "$spec" /backups/restore)")
  fi
  echo "Using $(basename "$file")" >&2

  local plain
  plain="$WORK/$(basename "${file%.gpg}").plain"
  if [[ "$file" == *.gpg ]]; then
    [[ -s "$BACKUP_PASSPHRASE_FILE" ]] || { echo "need the passphrase in $BACKUP_PASSPHRASE_FILE" >&2; return 1; }
    gpg --batch --yes --quiet --pinentry-mode loopback --passphrase-file "$BACKUP_PASSPHRASE_FILE" \
      --decrypt --output "$plain" "$file"
  else
    cp "$file" "$plain"
  fi
  pg_run pg_restore --list < "$plain" > /dev/null
  echo "$plain"
}

restore_into() {
  local db=$1 plain=$2
  pg_run pg_restore -U crispai -d "$db" --exit-on-error --no-owner < "$plain"
}

sql() { pg_run psql -X -q -At -v ON_ERROR_STOP=1 -U crispai -d "$1" -c "$2"; }

drill() {
  local plain db=crispai_restore_drill started
  started=$(date +%s)
  plain=$(obtain "$1")
  echo "Restoring into the scratch database $db"
  pg_run dropdb -U crispai --if-exists --force "$db"
  pg_run createdb -U crispai "$db"
  if ! restore_into "$db" "$plain"; then
    pg_run dropdb -U crispai --if-exists --force "$db"
    echo "DRILL FAILED: pg_restore stopped with an error" >&2
    return 1
  fi

  local restored live counts
  restored=$(sql "$db" "SELECT version_num FROM alembic_version")
  live=$(sql crispai "SELECT version_num FROM alembic_version" 2>/dev/null || echo unknown)
  counts=$(sql "$db" "SELECT format('users=%s recipes=%s comments=%s media=%s',
    (SELECT count(*) FROM users), (SELECT count(*) FROM recipes),
    (SELECT count(*) FROM comments), (SELECT count(*) FROM media))")
  pg_run dropdb -U crispai --force "$db"

  local line
  line="$(date -u +%FT%TZ) ok  $(basename "${plain%.plain}")  schema=$restored live=$live  $counts  $(( $(date +%s) - started ))s"
  echo "$line" | tee -a "$BACKUP_DIR/restore-drill.log"
  [[ "$restored" == "$live" ]] || echo "note: the backup's schema is older than the live one (a migration ran since)"
  metric crispai_backup_restore_drill_last_success_timestamp_seconds "$(date +%s)"
}

live() {
  local plain
  plain=$(obtain "$1")
  echo "Taking a safety dump of the current database first"
  "$BACKUP_HOME/backup.sh" --tag pre-restore

  local containers=()
  for svc in web worker api; do
    local id
    id=$(app_container "$svc")
    [[ -n "$id" ]] && containers+=("$id")
  done
  ((${#containers[@]})) && { echo "Stopping web, worker and api"; docker stop "${containers[@]}" > /dev/null; }

  echo "Replacing the crispai database"
  pg_run dropdb -U crispai --force crispai
  pg_run createdb -U crispai -O crispai crispai
  restore_into crispai "$plain"

  echo "Starting the app (migrations run first)"
  "$DEPLOY_DIR/deploy.sh"
  echo "Restored from $(basename "${plain%.plain}"). The safety dump is the newest pre-restore file in $BACKUP_DIR."
}

# Run the whole file before executing it: deploys update this checkout while it may be running.
main "$@"
exit
