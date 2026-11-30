# ADR-0002: Monorepo for API, clients and docs

- **Status:** Accepted
- **Date:** 2026-11-30

## Context
The API contract is consumed by the web app, the admin app and the Flutter app. If they live in separate repos, a contract change needs coordinated PRs across all of them, and the copies drift apart.

## Decision
A single repository with `apps/{api,web,admin,mobile}`, `packages/*`, `infra/` and `docs/`. TypeScript projects use pnpm workspaces + Turborepo. Python uses uv, and Flutter uses its own toolchain. A root `Makefile` gives every app the same task interface.

## Alternatives considered
| Option | Pros | Cons |
|---|---|---|
| Polyrepo | Independent access control | Contract drift, duplicate CI, PRs that must be coordinated |
| Nx / Bazel | Powerful task graph | Heavy for 3 languages and a small team |

## Consequences
Atomic contract changes are possible. CI must use path filters so that jobs stay fast. A mobile release is still triggered separately, by a tag.
