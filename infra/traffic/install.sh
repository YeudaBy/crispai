#!/usr/bin/env bash
# Install or update the staging traffic timer. Run as the user that runs the app (in the docker
# group); it asks for sudo only to install the systemd units. Safe to run again.
#   infra/traffic/install.sh           install the timer (needs the files in $TRAFFIC_DIR first)
#   infra/traffic/install.sh remove    stop and remove the timer
set -euo pipefail

cd "$(dirname "$0")"
repo=$(cd ../.. && pwd)
dir=${TRAFFIC_DIR:-$HOME/crispai-traffic}
units=(crispai-traffic.service crispai-traffic.timer)

if [[ "${1:-}" == remove ]]; then
  sudo systemctl disable --now crispai-traffic.timer 2> /dev/null || true
  for unit in "${units[@]}"; do sudo rm -f "/etc/systemd/system/$unit"; done
  sudo systemctl daemon-reload
  echo "Removed the traffic timer. $dir is left as it was."
  exit 0
fi

id -nG | tr ' ' '\n' | grep -qx docker || { echo "$(id -un) must be in the docker group" >&2; exit 1; }
install -d -m 700 "$dir"
for file in traffic.env accounts.json pool.json; do
  [[ -s "$dir/$file" ]] || { echo "$dir/$file is missing (see README.md)" >&2; exit 1; }
done
chmod 600 "$dir/traffic.env"

echo "Installing the systemd timer"
for unit in "${units[@]}"; do
  sed -e "s|@USER@|$(id -un)|" -e "s|@GROUP@|$(id -gn)|" -e "s|@REPO@|$repo|" -e "s|@DIR@|$dir|" \
    "systemd/$unit" | sudo tee "/etc/systemd/system/$unit" > /dev/null
done
sudo systemctl daemon-reload
sudo systemctl enable --now crispai-traffic.timer
systemctl list-timers crispai-traffic.timer --no-pager
echo "Logs: journalctl -u crispai-traffic.service"
