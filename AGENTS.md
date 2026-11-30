# AGENTS.md

Instructions for AI coding agents (Claude Code, Codex, Cursor, Copilot, and others) **and** human contributors working in this repository.
Each app has its own `AGENTS.md` with stack-specific rules. Read this file first, then the one for the app you are changing.

---

## 1. Orientation

- **What this is:** CrispAI, a recipe social network with a structured recipe editor and a cooking mode. Read [README.md](README.md) and [PLAN.md](PLAN.md) before doing non-trivial work.
- **Monorepo layout:**
  - `apps/api`: FastAPI + Pydantic v2 (Python 3.13, uv). → [apps/api/AGENTS.md](apps/api/AGENTS.md)
  - `apps/web`: Next.js public web app. → [apps/web/AGENTS.md](apps/web/AGENTS.md)
  - `apps/admin`: Next.js staff console. → [apps/admin/AGENTS.md](apps/admin/AGENTS.md)
  - `apps/mobile`: Flutter app. → [apps/mobile/AGENTS.md](apps/mobile/AGENTS.md)
  - `packages/api-client-ts`: **generated** TypeScript client. Never edit it by hand.
  - `docs/`: specs, conventions, ADRs. `legacy/nextjs/`: old prototype. **Read-only.** Do not modify it, import from it, or "fix" it.
- **Source of truth for:**
  - Product behavior: [docs/product-spec.md](docs/product-spec.md)
  - Data shape: [docs/data-model.md](docs/data-model.md)
  - API conventions: [docs/api-guidelines.md](docs/api-guidelines.md)
  - Code style and git: [docs/conventions.md](docs/conventions.md)
  - Security rules: [docs/security.md](docs/security.md)

## 2. Commands

Always use `make` targets from the repo root. They work the same everywhere and are what CI runs.

```bash
make help            # list everything
make infra-up        # start Postgres / Valkey / Mailpit
make setup           # install all deps
make lint            # all linters
make typecheck       # mypy / tsc / dart analyze
make test            # all tests
make gen-clients     # export OpenAPI + regenerate TS and Dart clients
make check           # lint + typecheck + test (run before finishing)
```

You can also run per-app targets: `make api-test`, `make web-lint`, `make mobile-test`, and so on. To run a single test:
- API: `cd apps/api && uv run pytest tests/path/test_x.py::test_name -x`
- Web/Admin: `pnpm --filter web test -- path/to/file`
- Mobile: `cd apps/mobile && flutter test test/path/x_test.dart`

## 3. Golden rules

1. **The contract comes first.** The API's Pydantic schemas define the contract. Any change to request or response shapes must:
   1. update the schemas in `apps/api`,
   2. run `make gen-clients`,
   3. commit the updated `apps/api/openapi.json` and the generated clients **in the same change**,
   4. update the client code that uses them.
   CI fails if the committed OpenAPI file is stale.
2. **Never hand-write API types in clients.** Import them from the generated client.
3. **Database changes only go through Alembic migrations.** Never edit a migration that has been merged; add a new one. Migrations must be backward compatible with the previous app version (expand → migrate → contract).
4. **No secrets in code, logs, fixtures or commits.** Use `.env` (git-ignored) locally and the secret manager in deployed environments. When you add a setting, add it to `.env.example` with a safe dummy value.
5. **Authorization runs on the server, every time.** Client checks are only for UX. Every endpoint declares its auth dependency explicitly, and every write checks ownership or role.
6. **The UI is Hebrew-only (RTL) for now.** There is no locale routing and no language switch, and you should not add translations. Still put every UI string in the message files (`apps/web/messages/he.json`, Flutter `app_he.arb`), never inline. Each **recipe carries its own `language`**: render recipe content with that `lang`/`dir`, so an English recipe reads left-to-right inside the Hebrew UI. Use logical CSS properties (`ms-`/`me-`, `start`/`end`) and `Directionality`-aware widgets.
7. **Accessibility is part of "done":** labels, focus order, contrast, hit targets of at least 44 × 44 px (48 dp on Android), and nothing that relies on color alone.
8. **Tests ship with the code.** Bug fix → regression test. New endpoint → API tests for success, validation, auth and permission. New UI flow → component test, plus an E2E test if it is a critical path.
9. **Keep changes small and focused.** Do not mix refactors with features. Do not reformat files you did not otherwise change.
10. **Do not add dependencies casually.** Prefer the standard library or what is already installed. If you add one, say why in the PR description, and pin it via the lockfile.

## 4. Workflow for agents

1. **Understand first.** Read the relevant spec and the surrounding code. Look for an existing pattern and follow it instead of inventing a new one.
2. **Plan** non-trivial changes briefly (in the PR description or a todo list) before editing.
3. **Implement** in the smallest coherent steps.
4. **Verify:** run `make check`, or the per-app equivalent, and fix every failure. Never disable lint rules, skip tests or add `# type: ignore` / `// @ts-ignore` / `// ignore:` to make a check pass, unless you add a comment explaining why it is correct.
5. **Document:** update docs, specs or ADRs if behavior or architecture changed. Update `PLAN.md` checkboxes and status when you complete a plan step.
6. **Commit** using Conventional Commits (`feat(api): add recipe fork endpoint`). See [docs/conventions.md](docs/conventions.md#git).

### Ask the human before you

- change the data model in a way that drops or renames columns, or migrates data,
- change auth, permissions, token handling, or anything listed in [docs/security.md](docs/security.md),
- add a new external service, a paid dependency, or a new top-level dependency,
- change CI/CD, infrastructure or deployment configuration,
- delete files outside the scope of your task.

### Never

- Commit `.env` files, credentials, private keys, or real user data.
- Run destructive commands against non-local databases or cloud resources.
- Push to `main` directly, or force-push shared branches.
- Edit generated files (`packages/api-client-ts/src/generated/**`, `apps/mobile/lib/api/generated/**`, `*.g.dart`, `*.freezed.dart`). Regenerate them instead.
- Modify anything under `legacy/`.

## 5. Definition of done

- [ ] It meets the acceptance criteria in the spec or issue.
- [ ] `make check` passes locally. CI is green.
- [ ] Tests cover the new behavior, including error and permission paths.
- [ ] OpenAPI and clients are regenerated if the API changed.
- [ ] Migrations are included, reversible and backward compatible.
- [ ] UI strings live in the Hebrew message files. The UI works in RTL and dark mode. Recipe content uses the recipe's own direction.
- [ ] It is accessible (labels, focus, contrast).
- [ ] No PII in logs. New settings are documented in `.env.example`.
- [ ] Docs, specs and ADRs are updated where needed.

## 6. Domain glossary

| Term | Meaning |
|---|---|
| **Recipe** | The aggregate root: metadata plus ingredient sections, step sections, media, taxonomy |
| **Ingredient line** | One row in an ingredient section: quantity (range), unit, ingredient, note, `raw_text` |
| **Section** | A named group of ingredients or steps ("For the sauce") |
| **Timer** | A duration attached to a step, shown as a tappable chip in the viewer and in cooking mode |
| **Revision** | An immutable snapshot written on publish |
| **Fork** | A copy of another user's recipe that keeps attribution (`forked_from_id`) |
| **Cooking mode** | The full-screen, wake-locked, step-by-step display |
| **Cooking session** | Saved progress in cooking mode (current step, checked items, running timers) |
| **Collection** | A user's named list of saved recipes ("cookbook") |
| **Cooked post** | An "I cooked this" photo and note attached to a recipe |
| **Staff** | Moderator, admin or super admin. Uses the admin console |
