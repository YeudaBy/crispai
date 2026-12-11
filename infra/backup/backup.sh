#!/usr/bin/env bash
# shellcheck source-path=SCRIPTDIR
# Back up CrispAI on its server. Run by the crispai-backup systemd timer (install.sh), and by the
# deploy workflow before each deploy.
#
#   infra/backup/backup.sh                    database dump, off-server copy, retention
#   infra/backup/backup.sh --media            also archive the media volume (only while photos
#                                             live on the server's disk; with R2 there is nothing to do)
#   infra/backup/backup.sh --tag pre-deploy   add a label to the file name
#
# Settings: infra/backup/.env.backup (install.sh creates it). Without BACKUP_S3_* the dump stays
# on this server only, which protects against mistakes but not against losing the server.
set -Eeuo pipefail
shopt -s inherit_errexit

main() {
  local here media=false tag=""
  here=$(cd "$(dirname "$0")" && pwd)
  while (($#)); do
    case "$1" in
      --media) media=true ;;
      --tag) tag=${2:?--tag needs a value}; shift ;;
      *) echo "unknown argument: $1" >&2; exit 2 ;;
    esac
    shift
  done
  [[ -z "$tag" || "$tag" =~ ^[a-z0-9-]+$ ]] || { echo "--tag: lowercase letters, digits and - only" >&2; exit 2; }

  # shellcheck source=lib.sh
  source "$here/lib.sh"
  load_settings "$here"

  exec 9>"$BACKUP_DIR/.lock"
  flock -w 900 9 || { echo "another backup is still running" >&2; exit 1; }
  trap 'metric crispai_backup_last_failure_timestamp_seconds "$(date +%s)"' ERR
  trap 'rm -f "$BACKUP_DIR"/*.partial' EXIT

  local stamp name dump
  stamp=$(date -u +%Y%m%dT%H%M%SZ)
  name="crispai-db-${stamp}${tag:+-$tag}.dump"
  dump="$BACKUP_DIR/$name"

  echo "Dumping the database to $name"
  pg_run pg_dump -U crispai -d crispai --format=custom --compress=6 > "$dump.partial"
  # A dump that pg_restore can't read is not a backup.
  pg_run pg_restore --list < "$dump.partial" > /dev/null
  mv "$dump.partial" "$dump"
  local file
  file=$(seal "$dump")
  echo "  $(du -h "$file" | cut -f1)  $(basename "$file")"
  metric crispai_backup_last_success_timestamp_seconds "$(date +%s)"
  metric crispai_backup_last_size_bytes "$(stat -c %s "$file")"

  if $media || [[ "$(date -u +%u)" == "${BACKUP_MEDIA_WEEKDAY:-7}" ]]; then
    if [[ "$(storage_backend)" == local ]]; then
      local archive="$BACKUP_DIR/crispai-media-${stamp}.tar"
      echo "Archiving the media volume"
      docker run --rm --user 0 --entrypoint tar -v "${MEDIA_VOLUME}:/media:ro" "$(api_image)" \
        -C /media -cf - . > "$archive.partial"
      mv "$archive.partial" "$archive"
      offsite_upload "$(seal "$archive")" media
    else
      echo "Photos are in object storage: no media archive needed"
    fi
  fi

  if offsite_enabled; then
    offsite_upload "$file" db
    metric crispai_backup_offsite_last_success_timestamp_seconds "$(date +%s)"
    offsite prune
  else
    echo "Off-server copy is off (no BACKUP_S3_BUCKET): this dump lives on this server only"
  fi

  # Local copies: keep BACKUP_KEEP_LOCAL_DAYS days, and always the newest database dump.
  find "$BACKUP_DIR" -maxdepth 1 -type f -name 'crispai-*' -mtime "+${BACKUP_KEEP_LOCAL_DAYS:-7}" \
    ! -name "$(basename "$file")" -print -delete | sed 's/^/  removed old local copy /'
}

# Encrypt a file for off-server storage when a passphrase is set up, and remove the plain copy.
# Prints the path of the file to keep.
seal() {
  local plain=$1
  if [[ -s "$BACKUP_PASSPHRASE_FILE" ]]; then
    gpg --batch --yes --quiet --pinentry-mode loopback --passphrase-file "$BACKUP_PASSPHRASE_FILE" \
      --symmetric --cipher-algo AES256 --output "$plain.gpg" "$plain"
    rm -f "$plain"
    echo "$plain.gpg"
  else
    offsite_enabled && { echo "refusing to upload unencrypted: $BACKUP_PASSPHRASE_FILE is missing" >&2; exit 1; }
    echo "$plain"
  fi
}

offsite_upload() {
  offsite_enabled || return 0
  echo "  copying to the bucket: $(offsite upload "/backups/$(basename "$1")" "$2")"
}

# Run the whole file before executing it: deploys update this checkout while it may be running.
main "$@"
exit
