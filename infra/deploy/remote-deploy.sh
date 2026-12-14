#!/usr/bin/env bash
# The server side of automatic deploys (.github/workflows/deploy.yml). GitHub Actions connects
# with a deploy key that may run only this script (a forced command in authorized_keys, see
# README "Automatic deploys"), so the key can deploy a commit from main and do nothing else.
#
#   deploy <staging|production> <commit-sha> <registry-user>
#       stdin: a short-lived token that can read the images from ghcr.io (may be empty)
#
# Steps: check the commit is on main, pull its images from ghcr.io, back up the database,
# check out the commit, run deploy.sh, check the site answers, and roll back to the previous
# commit and images if anything fails. It can also be run by hand with the same arguments.
set -Eeuo pipefail
shopt -s inherit_errexit

REGISTRY=ghcr.io/yeudaby

main() {
  # Arguments come from the forced command's SSH_ORIGINAL_COMMAND, or from the command line.
  local -a args
  if [[ -n "${SSH_ORIGINAL_COMMAND:-}" ]]; then
    read -r -a args <<< "$SSH_ORIGINAL_COMMAND"
  else
    args=("$@")
  fi
  [[ ${#args[@]} -eq 4 && "${args[0]}" == deploy ]] || usage
  local env=${args[1]} sha=${args[2]} user=${args[3]}
  [[ "$env" =~ ^(staging|production)$ ]] || usage
  [[ "$sha" =~ ^[0-9a-f]{40}$ ]] || usage
  [[ "$user" =~ ^[A-Za-z0-9-]{1,39}(\[bot\])?$ ]] || usage

  local token=""
  [[ -t 0 ]] || IFS= read -r token || true

  repo=$(cd "$(dirname "$0")/../.." && pwd)
  deploy_dir="$repo/infra/deploy"
  cd "$repo"
  log "deploy $env ${sha:0:12} requested"

  # The server must be the environment the images were built for (the web image bakes in its URL).
  local app_env
  app_env=$(env_value APP_ENV)
  [[ "$app_env" == "$env" ]] || fail "this server runs APP_ENV=${app_env:-unset}, not $env"

  # Only commits on main, and only from a checkout nobody is editing by hand.
  [[ -z "$(git status --porcelain --untracked-files=no)" ]] || fail "the checkout in $repo has local changes"
  local branch
  branch=$(git symbolic-ref -q --short HEAD || echo DETACHED)
  [[ "$branch" == main || "$branch" == DETACHED ]] || fail "the checkout is on branch $branch, not main"
  git fetch -q origin main
  git merge-base --is-ancestor "$sha" origin/main || fail "${sha:0:12} is not on main"

  pull_images "$env" "$sha" "$user" "$token"

  if [[ -f "$repo/infra/backup/.env.backup" ]]; then
    log "backing up the database first"
    "$repo/infra/backup/backup.sh" --tag pre-deploy || fail "the pre-deploy backup failed; nothing was changed"
  fi

  prev_commit=$(git rev-parse HEAD)
  prev_tag=$(env_value IMAGE_TAG)
  git checkout -q --detach "$sha"
  set_env IMAGE_TAG "$sha"

  if "$deploy_dir/deploy.sh" && healthy; then
    log "deploy $env ${sha:0:12} ok (was ${prev_tag:0:12})"
    refresh_monitoring
    prune_images "$sha" "$prev_tag"
    return 0
  fi

  log "deploy $env ${sha:0:12} FAILED, rolling back to ${prev_commit:0:12} / ${prev_tag:0:12}"
  git checkout -q --detach "$prev_commit"
  set_env IMAGE_TAG "$prev_tag"
  if "$deploy_dir/deploy.sh" && healthy; then
    log "rolled back to ${prev_tag:0:12}"
  else
    log "ROLLBACK FAILED: the site may be down"
  fi
  exit 1
}

usage() {
  echo "usage: deploy <staging|production> <40-char commit sha> <registry user>" >&2
  exit 2
}

log() { echo "$(date -u +%FT%TZ) $*" | tee -a "$HOME/crispai-deploys.log"; }
fail() { log "refused: $*"; exit 1; }

env_value() {
  grep -E "^$1=" "$deploy_dir/.env.prod" | tail -n1 | cut -d= -f2- || true
}

set_env() {
  if grep -q "^$1=" "$deploy_dir/.env.prod"; then
    sed -i "s|^$1=.*|$1=$2|" "$deploy_dir/.env.prod"
  else
    printf '%s=%s\n' "$1" "$2" >> "$deploy_dir/.env.prod"
  fi
}

# Pull the commit's images and give them the local names docker-compose.prod.yml uses.
pull_images() {
  local env=$1 sha=$2 user=$3 token=$4
  # The token is valid only while the GitHub job runs; keep it out of ~/.docker for good measure.
  cfg=$(mktemp -d)
  trap 'rm -rf "$cfg"' EXIT
  if [[ -n "$token" ]]; then
    printf '%s' "$token" | docker --config "$cfg" login ghcr.io -u "$user" --password-stdin > /dev/null
  fi
  log "pulling images for ${sha:0:12}"
  docker --config "$cfg" pull -q "$REGISTRY/crispai-api:$sha" > /dev/null
  docker --config "$cfg" pull -q "$REGISTRY/crispai-web:$sha-$env" > /dev/null
  docker tag "$REGISTRY/crispai-api:$sha" "crispai-api:$sha"
  docker tag "$REGISTRY/crispai-web:$sha-$env" "crispai-web:$sha"
}

# The site answers through Caddy, as a visitor would see it.
healthy() {
  local host port
  host=$(env_value SITE_HOST)
  port=$(env_value HTTPS_PORT)
  port=${port:-443}
  for _ in $(seq 1 20); do
    if curl -fsS --max-time 5 --resolve "$host:$port:127.0.0.1" "https://$host:$port/readyz" > /dev/null &&
      curl -fsS --max-time 10 --resolve "$host:$port:127.0.0.1" -o /dev/null "https://$host:$port/"; then
      return 0
    fi
    sleep 3
  done
  log "health check failed: /readyz or the home page did not answer"
  return 1
}

# Monitoring is its own Compose project (infra/monitoring). Bring it in line with this commit:
# dashboards, Vector and Prometheus config, and the play-stats exporter on the new API image.
# Only where monitoring is installed; a failure is logged and does not undo the app deploy.
refresh_monitoring() {
  local dir="$repo/infra/monitoring"
  [[ -f "$dir/.env.monitoring" ]] || return 0
  if "$dir/install.sh" > "$HOME/crispai-monitoring-refresh.log" 2>&1; then
    log "monitoring refreshed"
  else
    log "monitoring refresh FAILED, see ~/crispai-monitoring-refresh.log (the app deploy stands)"
  fi
}

# Keep the images of the current and previous deploys plus a few more for rollbacks.
prune_images() {
  local keep_a=$1 keep_b=$2 name tag
  for name in crispai-api crispai-web; do
    { docker images "$name" --format '{{.Tag}}' | grep -E '^[0-9a-f]{7,40}$' || true; } | tail -n +6 |
      while read -r tag; do
        [[ "$tag" == "$keep_a" || "$tag" == "$keep_b" ]] && continue
        docker rmi -f "$name:$tag" > /dev/null 2>&1 || true
      done
    { docker images "$REGISTRY/$name" --format '{{.Repository}}:{{.Tag}}' || true; } | tail -n +6 |
      xargs -r docker rmi > /dev/null 2>&1 || true
  done
  docker image prune -f > /dev/null || true
}

# Run the whole file before executing it: the deploy checks out a new version of this script.
main "$@"
exit
