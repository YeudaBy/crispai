# Infrastructure

- `docker/`: Dockerfiles for each deployable (api, web).
- `deploy/`: single-VPS Docker Compose deployment (Caddy, build-and-ship, deploy script). See [deploy/README.md](deploy/README.md).
- `backup/`: nightly encrypted Postgres dumps, an off-server copy in R2 and a monthly restore drill. See [backup/README.md](backup/README.md).
- `monitoring/`: Prometheus, Loki, Grafana and Vector next to the VPS deployment, with alert rules and `check.py`. See [monitoring/README.md](monitoring/README.md).
- `traffic/`: a timer on staging that has the test accounts use the site through the API every day. See [traffic/README.md](traffic/README.md).
- `play/`: `play_listing.py` pushes the Google Play store listing through the Play Developer API. See [docs/play-store.md](../docs/play-store.md).
- `terraform/`: cloud resources per environment (`envs/staging`, `envs/production`), plus reusable modules. They are added once hosting decision D1 in [PLAN.md](../PLAN.md#12-open-decisions) is made.

Local development infrastructure is defined in the root [`docker-compose.yml`](../docker-compose.yml).
See [docs/operations.md](../docs/operations.md).
