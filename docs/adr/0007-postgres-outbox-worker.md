# ADR-0007: Postgres outbox worker before Celery

- **Status:** Proposed (needs owner approval)
- **Date:** 2026-11-30
- **Amends:** ADR-0003 (background jobs)

## Context
ADR-0003 chose Celery with a Valkey broker. Phase 1 has only a few jobs: verification and reset emails, and image processing. Every job is already written to a transactional `outbox` table, so no job is lost if a request fails.

## Decision
For now, the worker (`python -m app.worker`) polls the `outbox` table directly. It claims due jobs with `SELECT … FOR UPDATE SKIP LOCKED`, so several workers can run safely. It retries failures with exponential backoff, up to 8 attempts.

Job handlers are plain async functions registered with `@job("name")`, and their payloads are JSON. Moving to Celery later is a contained change: the worker would relay outbox rows to Celery tasks that call the same handlers.

## Revisit when
- we need scheduled (cron-like) jobs beyond what a simple loop provides, or
- throughput is high enough that polling Postgres costs a noticeable share of database load, or
- we need separate queues with different worker pools and priorities.

## Consequences
There is no broker to run or monitor, and Valkey is used only for caching and rate limits. Jobs are visible and auditable in SQL. Polling adds latency of up to 1 s, which is fine for emails and image processing.
