# ADR-0003: FastAPI + Pydantic v2 + SQLAlchemy 2 + PostgreSQL

- **Status:** Accepted
- **Date:** 2026-11-30

## Context
The owner requires a Python REST API built with Pydantic. We need typed contracts, async I/O, a generated OpenAPI schema, and a relational store that fits a recipe aggregate with many child tables.

## Decision
- **FastAPI** on uvicorn. **Pydantic v2** models are the API contract.
- **SQLAlchemy 2.0 async** (asyncpg) + **Alembic** for migrations.
- **PostgreSQL 18**, using JSONB for revision snapshots, FTS + pg_trgm for search, and citext.
- **Celery** with **Valkey** for background jobs, using the transactional outbox pattern.
- Tooling: **uv**, **ruff**, **mypy --strict**, **pytest**.

## Alternatives considered
| Option | Why not |
|---|---|
| Django + DRF | Heavier, its serializers are weaker than Pydantic for the contract, and async support is partial |
| Litestar | Good, but a smaller ecosystem and community |
| SQLModel | Blurs the line between the ORM and the API schema, which we want to keep separate |
| MongoDB | Recipes have relational links (follows, likes, catalog links); Postgres JSONB covers the document-shaped parts |
| arq / Dramatiq | arq is in maintenance mode; Celery is the most widely used and supports beat scheduling |

## Consequences
We get a strongly typed contract and the OpenAPI schema for free. The team must be disciplined about async (never block the loop) and must keep ORM models separate from schemas.
