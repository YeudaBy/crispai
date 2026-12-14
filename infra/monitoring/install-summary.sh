#!/usr/bin/env bash
# Install or update the daily log summary email. Run as the user that runs the app, after
# install.sh; it asks for sudo only to install the systemd units. Safe to run again.
#   infra/monitoring/install-summary.sh          install the timer and send one summary now
#   infra/monitoring/install-summary.sh remove   stop and remove the timer
set -euo pipefail

cd "$(dirname "$0")"
repo=$(cd ../.. && pwd)
units=(crispai-log-summary.service crispai-log-summary.timer)

if [[ "${1:-}" == remove ]]; then
  sudo systemctl disable --now crispai-log-summary.timer 2> /dev/null || true
  for unit in "${units[@]}"; do sudo rm -f "/etc/systemd/system/$unit"; done
  sudo systemctl daemon-reload
  echo "Removed the log summary timer."
  exit 0
fi

[[ -f .env.monitoring ]] || { echo "run install.sh first" >&2; exit 1; }
grep -qE '^(SUMMARY_TO|ALERT_EMAIL_TO)=.+' .env.monitoring ||
  { echo "set SUMMARY_TO=<address> in infra/monitoring/.env.monitoring" >&2; exit 1; }
grep -qE '^SMTP_PASSWORD=re_' ../deploy/.env.prod ||
  { echo "SMTP_PASSWORD (the Resend key) is not set in infra/deploy/.env.prod" >&2; exit 1; }

python3 log_summary.py --print > /dev/null

for unit in "${units[@]}"; do
  sed -e "s|@USER@|$(id -un)|" -e "s|@GROUP@|$(id -gn)|" -e "s|@REPO@|$repo|" "systemd/$unit" |
    sudo tee "/etc/systemd/system/$unit" > /dev/null
done
sudo systemctl daemon-reload
sudo systemctl enable --now crispai-log-summary.timer
systemctl list-timers crispai-log-summary.timer --no-pager
echo "Sending one summary now to check the mail settings"
sudo systemctl start crispai-log-summary.service
journalctl -u crispai-log-summary.service -n 3 --no-pager
