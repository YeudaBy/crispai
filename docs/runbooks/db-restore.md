# Restore the database

Backups and the monthly drill are described in [infra/backup](../../infra/backup/README.md).
Restoring replaces the live database, so it is the last step, not the first.

## 1. Decide whether a restore is the fix

- **A bad deploy** (errors after a release, data intact): roll back the images instead,
  [deploy-and-rollback.md](deploy-and-rollback.md). Migrations are backward compatible, so the
  previous image runs on the newer schema.
- **Lost or damaged data** (a bad migration, a wrong delete, a broken disk): restore.

Note the time the damage happened. Everything written after the backup you restore is lost.

## 2. Pick the backup

```bash
cd ~/crispai
infra/backup/restore.sh list
```

Pick the newest dump from **before** the damage. Dumps are named by their UTC time, for example
`crispai-db-20261211T013000Z.dump.gpg`. Test it first; this does not touch live data:

```bash
infra/backup/restore.sh drill db/2026/12/crispai-db-20261211T013000Z.dump.gpg
```

## 3. Restore

```bash
infra/backup/restore.sh live db/2026/12/crispai-db-20261211T013000Z.dump.gpg --replace-live-data
```

It takes a `pre-restore` dump of the current database first, stops web, worker and api, replaces
the database, then runs `infra/deploy/deploy.sh` (migrations run, then the app starts).

## 4. Check

- `python3 infra/monitoring/check.py` and the site's home page.
- Sign in, open a recent recipe.
- Tell users if recent posts were lost, with the time range.

## On a new server

Install Docker, clone the repo to `~/crispai`, copy `infra/deploy/.env.prod` and
`infra/deploy/secrets/jwt_ed25519.pem` from your password manager or the old server if you can
(without the JWT key everyone is signed out; nothing else breaks), run `deploy.sh`, then put
`infra/backup/.env.backup` and `secrets/passphrase` back and restore as above. Point DNS at the
new server last.
