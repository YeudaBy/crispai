#!/usr/bin/env bash
# Run a staging traffic tool inside the image the API runs, as the user that runs the app.
#   infra/traffic/run.sh traffic          one run of the daily traffic helper (what the timer runs)
#   infra/traffic/run.sh clear [--yes]    delete the test accounts' recipe content (asks first)
#
# Everything it reads lives in $TRAFFIC_DIR (default ~/crispai-traffic), never in the repository:
#   traffic.env    TRAFFIC_BASE_URL and the password variables accounts.json names (chmod 600)
#   accounts.json  the test accounts, e.g. {"dana": {"login": "dana_quick", "password_env": "DANA_PASSWORD"}}
#   pool.json      recipes, comments and notes the accounts post (see apps/api/README.md)
#   state.json     written by the helper: what earlier runs posted
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
dir=${TRAFFIC_DIR:-$HOME/crispai-traffic}
action=${1:-}
shift || true
case "$action" in
  traffic) module=app.tools.daily_traffic; target=/traffic ;;
  clear) module=app.tools.clear_recipes; target=/traffic/accounts.json ;;
  *) echo "usage: $0 traffic | clear [--yes]" >&2; exit 2 ;;
esac

env_file="$dir/traffic.env"
[[ -f "$env_file" ]] || { echo "$env_file is missing (see $here/README.md)" >&2; exit 1; }
[[ "$(stat -c %a "$env_file")" == 600 ]] || { echo "$env_file must be chmod 600" >&2; exit 1; }
base_url=$(sed -n 's/^TRAFFIC_BASE_URL=//p' "$env_file" | tail -n1)
[[ -n "$base_url" ]] || { echo "set TRAFFIC_BASE_URL in $env_file" >&2; exit 1; }

# The image the running API uses, so the tools match the deployed code.
api=$(docker ps -q --filter label=com.docker.compose.project=crispai \
  --filter label=com.docker.compose.service=api | head -n1)
[[ -n "$api" ]] || { echo "the crispai api container is not running" >&2; exit 1; }
image=$(docker inspect -f '{{.Config.Image}}' "$api")

tty=(-i)
[[ -t 0 && -t 1 ]] && tty=(-it)
exec docker run --rm "${tty[@]}" --user "$(id -u):$(id -g)" --env-file "$env_file" \
  -v "$dir:/traffic" "$image" python -m "$module" "$target" --base-url "$base_url" "$@"
