#!/usr/bin/env bash
# Install or update scheduled backups on the CrispAI server. Run as the user that runs the app
# (in the docker group); it asks for sudo only to install the systemd timers.
#
#   infra/backup/install.sh          create settings and the passphrase, install the timers,
#                                    run one backup and one restore drill
#
# Safe to run again. Secrets are generated here and never leave the host, except the passphrase,
# which you copy to your password manager once (see README).
set -euo pipefail

cd "$(dirname "$0")"
here=$(pwd)
repo=$(cd ../.. && pwd)
umask 077

command -v gpg > /dev/null || { echo "gpg is missing: sudo apt-get install -y gnupg" >&2; exit 1; }
id -nG | tr ' ' '\n' | grep -qx docker || { echo "$(id -un) must be in the docker group" >&2; exit 1; }

if [[ ! -f .env.backup ]]; then
  echo "Creating .env.backup"
  sed "s|^BACKUP_DIR=.*|BACKUP_DIR=$HOME/crispai-backups|" .env.backup.example > .env.backup
fi

mkdir -p secrets && chmod 700 secrets
if [[ ! -s secrets/passphrase ]]; then
  echo "Generating the backup passphrase (secrets/passphrase)"
  openssl rand -base64 48 | tr -d '\n' > secrets/passphrase
  new_passphrase=true
fi
chmod 600 .env.backup secrets/passphrase

# Metrics for node-exporter's textfile collector, so monitoring can alert on a missing backup.
sudo install -d -m 755 -o "$(id -un)" -g "$(id -gn)" /var/lib/node_exporter/textfile

echo "Installing systemd timers"
for unit in crispai-backup.service crispai-backup.timer crispai-restore-drill.service crispai-restore-drill.timer; do
  sed -e "s|@USER@|$(id -un)|" -e "s|@GROUP@|$(id -gn)|" -e "s|@REPO@|$repo|" "systemd/$unit" |
    sudo tee "/etc/systemd/system/$unit" > /dev/null
done
sudo systemctl daemon-reload
sudo systemctl enable --now crispai-backup.timer crispai-restore-drill.timer

echo "First backup and restore drill"
"$here/backup.sh"
"$here/restore.sh" drill

systemctl list-timers 'crispai-*' --no-pager
if [[ "${new_passphrase:-false}" == true ]]; then
  cat <<EOF

A new passphrase encrypts the backups. Without it they can't be restored, and it lives only on
this server. Copy it into your password manager now:
  cat $here/secrets/passphrase
EOF
fi
