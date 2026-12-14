# Engineering conventions

## General
- **Formatting is automated.** Never argue about style; run the formatter. Settings in `.editorconfig` apply everywhere: UTF-8, LF, final newline, 2-space indent (4 for Python).
- **Naming:** use names from the domain glossary in [AGENTS.md](../AGENTS.md#6-domain-glossary). Write `recipe`, not `post`; `ingredient_line`, not `item`.
- **Comments** explain *why*, not *what*. Use TODOs only together with an issue link: `TODO(#123): …`.
- **No dead code.** Do not commit commented-out blocks. Delete code instead; git keeps the history.
- **Feature flags** gate unfinished features on `main`. Avoid long-lived branches.

## Git

### Branches
- `main` is always deployable and protected (requires a PR, green CI, and one review).
- Name branches `<type>/<short-description>`, for example `feat/cooking-mode-timers` or `fix/editor-autosave-race`.

### Commits: [Conventional Commits](https://www.conventionalcommits.org/)
```
<type>(<scope>): <imperative summary, ≤ 72 chars>

<body: what and why, wrapped at 100>

<footer: Refs #123 / BREAKING CHANGE: …>
```
- **Types:** `feat`, `fix`, `perf`, `refactor`, `test`, `docs`, `build`, `ci`, `chore`, `revert`.
- **Scopes:** `api`, `web`, `admin`, `mobile`, `client`, `infra`, `docs`, `repo`. Use more than one scope only if a change truly spans them, e.g. `feat(api,web): …`.
- Commit messages drive the changelog and release notes. Write them for people who will read them later.

### Pull requests
- Aim for **under 400 changed lines**, excluding generated files. Split larger work into stacked PRs.
- Fill in the PR template, link the issue, and add screenshots or recordings for UI changes. Include RTL and dark mode for visual changes.
- Use squash merge, with the PR title as the commit title (it must follow Conventional Commits).
- Reviews should be about correctness, security, clarity and tests. Prefix optional suggestions with `nit:`.

### Releases
- **API, web and admin** are deployed continuously from `main` to staging. Production deploys come from tags `vYYYY.MM.DD[-N]`.
- **Mobile** uses semver (`1.4.0+build`), released through the store tracks. Release notes are generated from commits with scope `mobile`.

## Python (`apps/api`)
- Python 3.13. Manage dependencies and run commands with **uv** (`uv add`, `uv run`). The lockfile `uv.lock` is committed.
- Use **ruff** for lint and format (rules: `E,F,W,I,N,UP,B,A,C4,SIM,RUF,ASYNC,S,PT,DTZ,T20,ERA`), and **mypy `--strict`**.
- Use type hints everywhere. Prefer `Annotated[...]` for FastAPI dependencies.
- **Pydantic v2:** use `BaseModel` with `ConfigDict(extra="forbid", frozen=True)` for inputs. Use `Field` for constraints and documentation. Name schemas `<Entity><Purpose>` (e.g. `RecipeCreate`, `RecipeRead`, `RecipeSummary`).
- Use async end to end: `asyncpg`, `AsyncSession`, `httpx.AsyncClient`. Never block the event loop; run CPU-heavy work in the worker.
- Raise domain exceptions (`NotFound`, `Forbidden`, `Conflict`, `PreconditionFailed`) from services. A single exception handler maps them to Problem Details.
- Get time from `core.clock.now()`, which is timezone-aware and can be frozen in tests. Never call `datetime.utcnow()`.
- Logging: `structlog`, JSON output, one event per line. Log ids, never emails, tokens or free text that users wrote.
- **Tests:** pytest, pytest-asyncio, `httpx.AsyncClient` with ASGI transport, factory-boy (or polyfactory) factories. Each test runs inside a transaction that is rolled back, against a real Postgres database (testcontainers in CI). Domain logic uses table-driven tests (`@pytest.mark.parametrize`).
- **Layout:** `tests/unit/` for pure domain logic, `tests/api/` for HTTP and DB tests, `tests/worker/` for task tests.

## TypeScript (`apps/web`, `apps/admin`, `packages/*`)
- Node 24 LTS, **pnpm** workspaces and **Turborepo**.
- `tsconfig` has `"strict": true`, `noUncheckedIndexedAccess` and `exactOptionalPropertyTypes`.
- Use ESLint (typescript-eslint strict, react-hooks, jsx-a11y, import order) and Prettier.
- **React:** function components only. Default to Server Components and add `"use client"` only where needed. Component names use PascalCase and file names use kebab-case (`recipe-card.tsx`).
- **State:** use TanStack Query for server state, URL search params for filter state, and React state or context for local UI state. Do not add a global store unless there is a clear need.
- **Styling:** Tailwind with design tokens in `tailwind.config`. Use logical properties (`ps-4`, `me-2`, `text-start`) so RTL works automatically. Do not use magic hex values in components.
- **UI text:** `next-intl` with messages in `messages/he.json` (Hebrew-only UI, no locale routing). Keys are namespaced: `recipe.editor.addIngredient`.
- **Forms:** react-hook-form + zod. Zod schemas may be derived from the generated OpenAPI types; do not duplicate validation rules by hand.
- **Tests:** Vitest + Testing Library for units and components, Playwright for E2E (runs in CI against the API with docker-compose), axe checks inside the Playwright tests.

## Dart / Flutter (`apps/mobile`)
- Flutter stable, with the version pinned in `.fvmrc` (FVM). Follow the *Effective Dart* guide.
- Lints: `very_good_analysis` (or `flutter_lints` + strict rules). `dart format` with line length 100.
- **Architecture:** feature-first (`lib/features/<f>/{data,domain,presentation}`), plus `lib/core/` (theme, router, network, storage, l10n).
- **State:** Riverpod with code generation (`@riverpod`). No business logic in widgets.
- **Models:** `freezed` + `json_serializable`. Generated files (`*.g.dart`, `*.freezed.dart`) are committed and never edited by hand.
- **Navigation:** go_router with typed routes. Deep links follow the web URLs (`/r/:id`, `/@:handle`); see [deep-links.md](deep-links.md).
- **UI text:** `flutter gen-l10n` with `app_he.arb` (Hebrew-only UI).
- **Tests:** unit tests for domain and repositories, widget tests for screens, golden tests for cooking-mode layouts (LTR and RTL, light and dark), and `integration_test` for critical flows.

## SQL and migrations
- Alembic autogenerate is only a starting point. **Always review and edit** the generated migration.
- One logical change per migration. The file name has the form `YYYYMMDD_HHMM_<slug>.py`.
- Every migration must implement `downgrade()` (or raise with a clear reason if it truly cannot be reversed).
- Use `CREATE INDEX CONCURRENTLY` (in an autocommit block) for large tables. When adding a `NOT NULL` column to a table that has data, add it as nullable, backfill it, then add the constraint.

## Testing pyramid and coverage
| Layer | Tooling | Expectation |
|---|---|---|
| Unit (domain) | pytest / vitest / flutter_test | Every branch of parsing, scaling, permissions |
| API integration | pytest + real Postgres | Every endpoint: happy path, validation, 401, 403, 404 |
| Component | Testing Library / widget tests | Interactive components, especially the editor and cooking mode |
| E2E | Playwright / integration_test | Critical journeys only (sign up, create, publish, cook, moderate) |
| Contract | OpenAPI drift check | Always |
API domain code must keep at least 80 % coverage. Coverage targets are not enforced for UI code; the review checks UI tests instead.

## Dependencies

- Dependabot opens at most one PR per ecosystem a month, with every minor and patch update in
  it, plus grouped security updates whenever an advisory is published. Merge it once CI is green.
- Major versions are not proposed automatically. Take them by hand, one per PR, with the
  migration notes read and the affected app's tests run. Known holds: `@types/node` follows the
  Node 24 runtime; TypeScript 7 waits for openapi-typescript support.
