# Architecture Decision Records

We record significant decisions here, following [Michael Nygard's format](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions).

- Copy [template.md](template.md) to `NNNN-short-title.md` and use the next number.
- ADRs are **immutable** once accepted. To change a decision, write a new ADR and mark the old one as *Superseded*.
- Open a PR containing the ADR **before** making the change.

| # | Title | Status |
|---|---|---|
| [0001](0001-record-architecture-decisions.md) | Record architecture decisions | Accepted |
| [0002](0002-monorepo.md) | Monorepo for API, clients and docs | Accepted |
| [0003](0003-api-stack.md) | FastAPI + Pydantic v2 + SQLAlchemy 2 + PostgreSQL | Accepted |
| [0004](0004-search.md) | Postgres full-text search at launch | Accepted |
| [0005](0005-auth.md) | Self-hosted token auth (JWT access + rotating refresh) | Accepted |
| [0006](0006-generated-clients.md) | Generated API clients from OpenAPI | Accepted |
| [0007](0007-postgres-outbox-worker.md) | Postgres outbox worker before Celery | Proposed |
| [0008](0008-web-session-bff.md) | Web sessions: both tokens in httpOnly cookies, BFF proxy | Proposed |
| [0009](0009-vps-monitoring.md) | Monitoring on the VPS with Prometheus, Loki and Grafana | Accepted |
