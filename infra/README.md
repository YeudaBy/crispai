# Infrastructure

- `docker/`: Dockerfiles for each deployable (api, web, admin). These are added during scaffolding.
- `terraform/`: cloud resources per environment (`envs/staging`, `envs/production`), plus reusable modules. They are added once hosting decision D1 in [PLAN.md](../PLAN.md#12-open-decisions) is made.

Local development infrastructure is defined in the root [`docker-compose.yml`](../docker-compose.yml).
See [docs/operations.md](../docs/operations.md).
