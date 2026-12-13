# Deploy and roll back

## Automatic (GitHub Actions)

[`.github/workflows/deploy.yml`](../../.github/workflows/deploy.yml) builds both images for a commit
on main, pushes them to ghcr.io and runs [`infra/deploy/remote-deploy.sh`](../../infra/deploy/remote-deploy.sh)
on the server over SSH. Setup: [infra/deploy/README.md](../../infra/deploy/README.md#automatic-deploys).

- **Staging** deploys after CI passes on main, once the repository variable `AUTO_DEPLOY_STAGING`
  is `true`.
- **Production**: Actions → Deploy → Run workflow → `production`, optionally with a commit. The api
  image is the one staging ran.

On the server each deploy backs up the database, checks out the commit, runs `deploy.sh` and checks
`/readyz` and the home page through Caddy. If any step fails it checks out the previous commit,
puts back the previous images and runs `deploy.sh` again, and the workflow fails. Every attempt
is a line in `~/crispai-deploys.log`.

## Roll back by hand

Any earlier commit on main can be deployed again:

- Actions → Deploy → Run workflow, with that commit's full SHA, or
- on the server: set `IMAGE_TAG=<sha>` in `infra/deploy/.env.prod` and run `infra/deploy/deploy.sh`
  (the images of the last five deploys are kept).

Migrations only add (expand, migrate, contract), so an older image runs on a newer schema. If a
migration damaged data, see [db-restore.md](db-restore.md).

## Manual deploy (no Actions)

`infra/deploy/build-and-ship.sh <user>@<host>` on a machine with Docker, then `deploy.sh` on the
server. See [infra/deploy/README.md](../../infra/deploy/README.md#deploy).
