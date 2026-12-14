#!/usr/bin/env bash
# Build $TRAFFIC_DIR/pool.json (default ~/crispai-traffic) for the daily traffic helper.
#   infra/traffic/build-pool.sh
# The recipe text comes from git history (the old staging content, commit 3010789), so no test
# content lives in the repository. Photos are looked up on Wikidata and Wikimedia Commons, free
# licenses only, each with a credit line (apps/api/app/tools/traffic_pool.py). It runs inside the
# image the API runs. An existing pool.json is kept as pool.json.old.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
dir=${TRAFFIC_DIR:-$HOME/crispai-traffic}
content_commit=3010789

api=$(docker ps -q --filter label=com.docker.compose.project=crispai \
  --filter label=com.docker.compose.service=api | head -n1)
[[ -n "$api" ]] || { echo "the crispai api container is not running" >&2; exit 1; }
image=$(docker inspect -f '{{.Config.Image}}' "$api")

umask 077
mkdir -p "$dir"
work=$(mktemp -d "$dir/pool.XXXXXX")
trap 'rm -rf "$work"' EXIT
git -C "$repo" cat-file -e "$content_commit" 2>/dev/null || git -C "$repo" fetch -q origin main
git -C "$repo" show "$content_commit:apps/api/app/seed/staging_content.py" > "$work/staging_content.py"
chmod 755 "$work"
docker run --rm --user "$(id -u):$(id -g)" -v "$work:/work" "$image" \
  python -m app.tools.traffic_pool /work/staging_content.py /work/pool.json
[[ -f "$dir/pool.json" ]] && mv "$dir/pool.json" "$dir/pool.json.old"
install -m 600 "$work/pool.json" "$dir/pool.json"
echo "wrote $dir/pool.json"
