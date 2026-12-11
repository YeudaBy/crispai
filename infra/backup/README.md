# Backups

Nightly Postgres dumps on the server, an encrypted copy in a Cloudflare R2 bucket, and a monthly
restore drill that proves the newest backup can be restored. Runbook for a real restore:
[docs/runbooks/db-restore.md](../../docs/runbooks/db-restore.md).

```
03:30 nightly  crispai-backup.timer ─► backup.sh
                 pg_dump (custom format, inside the postgres container) ─► pg_restore --list check
                 ─► gpg AES-256 with secrets/passphrase ─► ~/crispai-backups (7 days)
                 ─► R2 bucket db/YYYY/MM/… (offsite.py in the api image) ─► bucket retention
                 Sundays, while photos are on local disk: the media volume as a tar, same path
04:30 on the 1st  crispai-restore-drill.timer ─► restore.sh drill
                 newest backup from the bucket ─► decrypt ─► restore into crispai_restore_drill
                 ─► compare schema version and row counts ─► drop ─► restore-drill.log
before each automatic deploy: backup.sh --tag pre-deploy
```

| What | Where | Kept |
|---|---|---|
| Database dumps | `~/crispai-backups` on the server | 7 days (`BACKUP_KEEP_LOCAL_DAYS`) |
| Database dumps | R2 bucket, `db/` | every dump for 14 days, then one per week for 8 weeks and one per month for 12 months |
| Media archives (local disk only) | R2 bucket, `media/` | newest 4 |
| Drill results | `~/crispai-backups/restore-drill.log` | always |

With nightly dumps a lost server loses at most a day of data (RPO 24 h). Restoring takes a few
minutes at today's size. Point-in-time recovery (WAL archiving) can come later if a day is too much.

## Install

On the server, as the user that runs the app (in the `docker` group), after `deploy.sh`:

```bash
cd ~/crispai && git pull
infra/backup/install.sh
```

It creates `infra/backup/.env.backup` and `infra/backup/secrets/passphrase` (both git-ignored,
mode 600), installs the systemd timers (sudo), then runs one backup and one drill. **Copy the
passphrase into a password manager**: backups can't be decrypted without it, and a lost server
takes its copy with it.

### Off-server copy (R2)

Without a bucket the dumps stay on the server, which covers mistakes but not losing the server.

1. In Cloudflare R2, create a bucket of its own, for example `crispai-backups` (not the media
   bucket), and an R2 API token with **Object Read & Write on that bucket only**.
2. Fill `BACKUP_S3_BUCKET`, `BACKUP_S3_ENDPOINT_URL`, `BACKUP_S3_ACCESS_KEY_ID` and
   `BACKUP_S3_SECRET_ACCESS_KEY` in `infra/backup/.env.backup`. The keys go in that file only.
3. `infra/backup/backup.sh`, then `infra/backup/restore.sh list` shows the copy in the bucket.

Files are encrypted before they leave the server; `backup.sh` refuses to upload without the
passphrase. The upload runs `offsite.py` inside the app's own API image (which has boto3), so the
host needs only `gpg`.

## Use

```bash
infra/backup/backup.sh                  # back up now
infra/backup/backup.sh --media          # and archive the media volume now
infra/backup/restore.sh list            # what exists, here and in the bucket
infra/backup/restore.sh drill           # test-restore the newest backup (live data untouched)
journalctl -u crispai-backup -n 50      # last runs
systemctl list-timers 'crispai-*'
```

`backup.sh` writes `crispai_backup_*` gauges for node-exporter's textfile collector into
`/var/lib/node_exporter/textfile` when that directory exists, so monitoring can alert on a backup
that stopped (see the go-live plan).

## Tests

`python3 -m unittest discover -s infra/backup` checks the retention rules (CI runs it with
shellcheck on these scripts). The scripts were also run end to end against a local Postgres and
an S3 stand-in: backup, bucket copy, drill from the bucket, and a drill with a wrong passphrase
(it stops).
