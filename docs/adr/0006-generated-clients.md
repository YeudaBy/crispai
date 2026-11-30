# ADR-0006: Generated API clients from OpenAPI

- **Status:** Accepted
- **Date:** 2026-11-30

## Context
Clients written in two languages (TS and Dart) must stay in sync with the API.

## Decision
FastAPI exports `apps/api/openapi.json`, which is committed. `make gen-clients` generates:
- `packages/api-client-ts` with `openapi-typescript` (types) + `openapi-fetch` (runtime)
- `apps/mobile/lib/api/generated` with `openapi-generator` (`dart-dio`)

CI regenerates the clients and fails if `git diff` is not empty. Operation ids are stable, so generated method names do not change unexpectedly.

## Consequences
Contract changes show up in the PR diff, and type errors appear in clients at compile time. Generated code must never be edited by hand. Customizations go in wrapper modules instead.
