# AGENTS.md: `apps/api`

FastAPI + Pydantic v2 REST API and Celery worker. Read the [root AGENTS.md](../../AGENTS.md) first.

## Stack
Python 3.13 · uv · FastAPI · Pydantic v2 + pydantic-settings · SQLAlchemy 2.0 async (asyncpg) · Alembic · Celery + Valkey · structlog · OpenTelemetry · pytest.

## Commands (run from `apps/api`)
```bash
uv sync                                   # install
uv run fastapi dev app/main.py            # dev server :8000
uv run celery -A app.worker worker -l info
uv run alembic revision --autogenerate -m "add_x"   # then REVIEW the file
uv run alembic upgrade head
uv run ruff check . && uv run ruff format --check .
uv run mypy app
uv run pytest -x                          # needs `make infra-up` (or testcontainers)
uv run python -m app.cli export-openapi   # writes openapi.json
```

## Structure
See [docs/architecture.md §2](../../docs/architecture.md#2-api-service-appsapi). Each module (`app/modules/<name>/`) contains `router.py`, `schemas.py`, `service.py`, `repository.py`, `models.py`, and optionally `domain/` and `tasks.py`.

## Rules
- **Routers are thin.** They parse input, call one service function, and return a schema. No queries, no business rules.
- **Services own transactions and authorization.** They receive `CurrentUser | None` explicitly.
- **`domain/` is pure.** No I/O, no ORM, no FastAPI imports. Scaling, unit conversion, ingredient and timer parsing belong here, with exhaustive table-driven tests in English **and** Hebrew.
- **Schemas are separate from models.** Input schemas use `extra="forbid"`. Every field has constraints and a `description`.
- Every route sets `operation_id="<module>_<action>"`, `response_model`, `responses` (errors) and `tags`. Never rename an operation id casually, because the generated client method names come from it.
- Every route declares exactly one auth dependency (`public`, `optional_user`, `current_user`, `verified_user`, `require_staff(...)`). A test enforces this.
- Admin routes write to `audit_logs` through `audit.record(...)`. No exceptions.
- Enqueue jobs through the outbox (`outbox.enqueue(...)`) inside the transaction. Never call `.delay()` directly from a request.
- Use `app.core.ids.new_id()` (UUIDv7) for ids and `app.core.clock.now()` for time.
- After changing any schema or route, run `make gen-clients` from the repo root and commit the results.

## Testing checklist for a new endpoint
- [ ] happy path (status, body, headers such as `ETag` and `Location`)
- [ ] validation error (422 with the correct `code`)
- [ ] unauthenticated (401) and forbidden (403 or 404)
- [ ] not found
- [ ] side effects (counters, outbox rows, audit log)
