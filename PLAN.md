# Crispi: Platform Build Plan

> This is the master plan. It says **what** we build, in **what order**, and **how we know each step is done**.
> Details live in `docs/`. This file links to them rather than copying them.
> Update this file whenever scope or sequencing changes. Treat it as a living document, not an archive.

**Last updated:** 2026-12-01 · **Owner:** @YeudaBy

---

## Table of contents

1. [Vision and goals](#1-vision-and-goals)
2. [Users and roles](#2-users-and-roles)
3. [Scope: MVP vs later](#3-scope-mvp-vs-later)
4. [Technology decisions](#4-technology-decisions)
5. [Data model (summary)](#5-data-model-summary)
6. [API surface (summary)](#6-api-surface-summary)
7. [Client applications](#7-client-applications)
8. [Non-functional requirements](#8-non-functional-requirements)
9. [Roadmap: phases, steps, exit criteria](#9-roadmap-phases-steps-exit-criteria)
10. [Migration from the legacy prototype](#10-migration-from-the-legacy-prototype)
11. [Risks and mitigations](#11-risks-and-mitigations)
12. [Open decisions](#12-open-decisions)
13. [Success metrics](#13-success-metrics)

---

## 1. Vision and goals

**Vision:** the best place to *keep*, *share* and *cook* recipes. It is a social network where every post is a structured, cookable recipe.

### Goals

| # | Goal | Measured by |
|---|---|---|
| G1 | Writing a recipe is fast and pleasant | Median time to publish a 10-ingredient recipe < 5 min |
| G2 | Cooking from a recipe on a phone or tablet is better than paper | Cooking-mode sessions per week; completion rate |
| G3 | Discovery and social loops bring people back | D7 / D30 retention, follows per user, saves per recipe |
| G4 | The platform is safe, moderated and trustworthy | Report-to-action time; spam rate |
| G5 | The platform is production-grade from day one | SLOs met, CI green, zero critical vulnerabilities |

### Non-goals (for now)

- Grocery delivery or e-commerce integrations.
- Video hosting. We support images only at launch; videos may be added later.
- Real-time chat or DMs.
- Paid or premium tiers. The data model should not block them.

---

## 2. Users and roles

| Role | Who | Can |
|---|---|---|
| **Guest** | Not logged in | Browse public recipes and profiles, search, use cooking mode on public recipes |
| **Member** | Registered user | Everything a guest can, plus create and edit their own recipes, follow, like, save, comment, rate, fork, report |
| **Verified creator** | Member with a badge | Same permissions as a member, with a badge and priority in discovery |
| **Moderator** | Staff | Admin console: review reports, hide content, warn or suspend users |
| **Admin** | Staff | Everything a moderator can, plus manage roles, taxonomy, feature flags, announcements, and view system metrics |
| **Super admin** | Owner | Everything an admin can, plus manage admins and use dangerous operations (hard delete, data export) |

Roles are enforced **server-side** using RBAC plus resource ownership checks. See [docs/security.md](docs/security.md).

---

## 3. Scope: MVP vs later

### MVP (public launch)

**Accounts**
- Sign up and log in with email + password, Google, or Apple (Apple is required on iOS when other social logins are offered).
- Email verification and password reset.
- Profile: display name, handle, avatar, bio, links.
- Delete account and export my data (GDPR).

**Recipes: editor**
- Structured editor: title, description, cover image, gallery, servings, prep/cook/rest times, difficulty, cuisine, categories, tags, dietary flags.
- Ingredient **sections** ("For the dough") with lines: quantity (including ranges like "2–3"), unit, ingredient, preparation note, and an optional flag.
- Step **sections** with steps: text, optional image, **timers** (detected automatically from text such as "bake 25 min", and editable), linked ingredients.
- Equipment list, tips and notes, source attribution (URL or book).
- Autosaved drafts, drag-to-reorder, keyboard-first input, and paste-to-parse an ingredient list.
- Visibility: public, unlisted, or private. Status: draft, published, or archived.
- Revision history: a snapshot of the recipe is stored on every publish.

**Recipes: viewer**
- Clean layout that is SEO-friendly (schema.org `Recipe` JSON-LD), plus print view.
- Servings scaler, ingredient checkboxes. Units follow the reader's settings (metric/imperial), with no toggle on the page.

**Cooking mode** (see [docs/product-spec.md §4](docs/product-spec.md#4-cooking-mode))
- Full-screen, large type, one step per screen, swipe, tap or keyboard navigation.
- Screen stays awake (Wake Lock API on web, `wakelock_plus` on Flutter).
- Shows the ingredients used in the current step with scaled quantities.
- Several timers can run at once, with sound and vibration. On mobile they keep running in the background.
- Resumes where you left off. On mobile it works offline for saved recipes.

**Social**
- Follow and unfollow. Home feed of followed creators plus a discovery feed.
- Like, save to collections ("cookbooks"), share links.
- Comments with one level of replies. The author can pin a comment.
- Ratings, plus "I cooked this" posts with a photo and note.
- Fork (remix) a recipe, with attribution to the original.
- In-app notifications. Push notifications on mobile.
- Report content, block users.

**Discovery**
- Full-text search (title, ingredients, tags) with filters for category, time, diet and difficulty.
- Trending, new, and editor's picks.

**Admin console**
- Dashboard (signups, DAU, recipes per day, open reports).
- User management: search, view, change role, suspend or ban, verify creator.
- Content management: recipes and comments. Hide, restore, feature.
- Moderation queue: reports, with actions and resolution notes.
- Taxonomy: categories, tags, units, cuisines, dietary flags.
- Audit log of every staff action.
- Feature flags and announcements.

### Later (post-launch backlog, roughly prioritized)

1. **AI import:** recipe from a URL, pasted text or a photo of a cookbook page → structured draft.
2. Shopping list generated from recipes, merged across recipes and grouped by aisle.
3. Meal planner (weekly calendar).
4. Nutrition estimates per serving, using an ingredient catalog with nutrition data.
5. Hands-free cooking mode with voice commands ("next", "repeat", "start timer").
6. Smart-display and tablet "kitchen kiosk" layout, and Chromecast.
7. Collaborative recipes (co-authors) and shared collections.
8. Localized ingredient catalog and translation of recipes.
9. Creator analytics.
10. Video steps.

---

## 4. Technology decisions

Each significant decision has an ADR in [docs/adr](docs/adr). Summary:

| Area | Choice | Why |
|---|---|---|
| Repo | **Monorepo** (apps + packages) | One PR can change the API and its clients atomically, with shared CI and docs. [ADR-0002](docs/adr/0002-monorepo.md) |
| API | **FastAPI + Pydantic v2**, Python 3.13 | Typed, async, OpenAPI generated automatically from models. [ADR-0003](docs/adr/0003-api-stack.md) |
| Python tooling | **uv** (deps, venv, Python), **ruff** (lint and format), **mypy --strict**, **pytest** | Fast, single-binary tools that are the current standard |
| ORM / migrations | **SQLAlchemy 2.0 (async) + Alembic** | Mature, typed, explicit migrations |
| Database | **PostgreSQL 18** | Relational core, JSONB for snapshots, FTS + `pg_trgm` for search |
| Cache / queue broker | **Valkey 8** (open-source Redis fork) | Rate limits, caching, Celery broker |
| Background jobs | **Celery** | Image processing, notifications, emails, feed fan-out, search reindex |
| Object storage | **S3-compatible** (AWS S3 or Cloudflare R2) behind a `Storage` interface. A local filesystem driver is used in dev | Presigned uploads, CDN in front |
| Search | **Postgres FTS** at launch. Move to Meilisearch or OpenSearch only when metrics show it is needed | Avoids running another stateful service. [ADR-0004](docs/adr/0004-search.md) |
| Auth | Own auth service in the API: **short-lived JWT access tokens (15 min) + rotating opaque refresh tokens**. **Argon2id** for passwords. OAuth via Google and Apple | Works the same for web, mobile and admin. No vendor lock-in. [ADR-0005](docs/adr/0005-auth.md) |
| Web | **Next.js (App Router) + TypeScript + Tailwind + TanStack Query** | SSR/ISR for recipe SEO, strong ecosystem, continuity with the prototype |
| Admin | **Separate Next.js app** using the same stack, plus TanStack Table | Isolated deploy and domain, can sit behind SSO or VPN, shares tooling with web |
| Mobile | **Flutter** (stable) · Riverpod · go_router · Dio · freezed · Drift (offline) · wakelock_plus | One codebase for iOS and Android, offline-first |
| API clients | **Generated from OpenAPI**: `openapi-typescript` + `openapi-fetch` (TS), `openapi-generator` dart-dio (Flutter) | Contract-first, so clients and API cannot drift |
| TS monorepo tooling | **pnpm workspaces + Turborepo** | Caching, task graph |
| CI/CD | **GitHub Actions** | Lint, test and build per app, OpenAPI drift check, container build |
| Infra | **Docker** images, **Terraform** for cloud resources | Reproducible environments |
| Observability | **OpenTelemetry** (traces), **structured JSON logs**, **Prometheus** metrics, **Sentry** (errors, all apps) | Standard and vendor-neutral |
| Language | **Hebrew-only UI (RTL)** at launch. Recipes carry their own language and direction. UI strings are kept in message files, so translation stays possible later | The launch market is Israel. Translation is not worth its cost yet |

---

## 5. Data model (summary)

Full definitions, including field types, constraints and indexes, are in **[docs/data-model.md](docs/data-model.md)**.

General rules:
- Primary keys are UUIDv7, so they sort by time.
- All tables have `created_at` and `updated_at`.
- User-generated content tables have `deleted_at` (soft delete).
- All timestamps are `timestamptz` and stored in UTC.
- Quantities are stored as `numeric`, never as floats or strings.

```
users ─┬─< auth_identities          (password / google / apple)
       ├─< refresh_tokens
       ├─< follows >── users
       ├─< blocks  >── users
       ├─< recipes ─┬─< recipe_ingredient_sections ─< recipe_ingredients >─? ingredients (catalog)
       │            ├─< recipe_step_sections ─< recipe_steps ─< step_timers
       │            │                                        └─< step_ingredient_refs
       │            ├─< recipe_media
       │            ├─< recipe_equipment >── equipment (catalog)
       │            ├─< recipe_tags >── tags
       │            ├─< recipe_categories >── categories
       │            ├─< recipe_revisions        (JSONB snapshot per publish)
       │            └── forked_from_id ──> recipes
       ├─< likes  >── recipes
       ├─< collections ─< collection_items >── recipes
       ├─< comments (parent_id for replies) >── recipes
       ├─< ratings / cooked_posts >── recipes
       ├─< cooking_sessions >── recipes       (resume position, checked items)
       ├─< notifications
       ├─< device_tokens                       (push)
       └─< reports >── (recipe | comment | user)

staff:  audit_logs, feature_flags, announcements, moderation_actions
taxonomy: categories, tags, cuisines, units, dietary_flags, ingredients, equipment
```

**Key modelling decisions**
- An **ingredient line** stores `quantity_min`, `quantity_max` (for ranges), `unit_id` (a canonical unit, which allows conversion), `ingredient_id` (optional link to the catalog) **and** `raw_text`, the original line, kept for display fallback and for re-parsing.
- **Timers** are their own rows attached to steps (`duration_seconds`, `label`), so cooking mode never has to parse text at runtime.
- **Step–ingredient links** let cooking mode show "you need: 200 g flour, 2 eggs" on each step.
- **Counters** such as like count and save count are denormalized onto `recipes` and updated transactionally or by a job. Exact counts can always be recomputed.
- **Revisions:** publishing writes an immutable JSONB snapshot. Forks reference the source recipe and revision.
- **Optimistic concurrency:** `recipes.version` is incremented on every write. Clients send `If-Match`.

---

## 6. API surface (summary)

Base path: `/v1`. Conventions are in **[docs/api-guidelines.md](docs/api-guidelines.md)**: snake_case JSON, cursor pagination, RFC 9457 errors, `Idempotency-Key`, ETags. The OpenAPI schema is served at `/openapi.json` and committed to `apps/api/openapi.json`.

| Group | Endpoints (abridged) |
|---|---|
| Auth | `POST /auth/register` · `POST /auth/login` · `POST /auth/oauth/{provider}` · `POST /auth/refresh` · `POST /auth/logout` · `POST /auth/verify-email` · `POST /auth/password/forgot` · `POST /auth/password/reset` |
| Me | `GET/PATCH /me` · `DELETE /me` · `POST /me/export` · `GET/PUT /me/preferences` · `POST/DELETE /me/devices` |
| Users | `GET /users/{handle}` · `GET /users/{handle}/recipes` · `POST/DELETE /users/{id}/follow` · `GET /users/{id}/followers` · `GET /users/{id}/following` · `POST/DELETE /users/{id}/block` |
| Recipes | `GET /recipes` (search and filters) · `POST /recipes` (create draft) · `GET /recipes/{id}` · `PUT /recipes/{id}` (full document, `If-Match`) · `PATCH /recipes/{id}` · `DELETE /recipes/{id}` · `POST /recipes/{id}/publish` · `POST /recipes/{id}/archive` · `POST /recipes/{id}/fork` · `GET /recipes/{id}/revisions` · `GET /recipes/{id}/scaled?servings=&system=` |
| Parsing | `POST /parse/ingredients` (free text → structured lines) · `POST /parse/timers` |
| Media | `POST /media/uploads` (presigned URL) · `POST /media/{id}/complete` |
| Social | `POST/DELETE /recipes/{id}/like` · `GET/POST /recipes/{id}/comments` · `PATCH/DELETE /comments/{id}` · `POST /comments/{id}/pin` · `PUT /recipes/{id}/rating` · `GET/POST /recipes/{id}/cooked` |
| Collections | `GET/POST /collections` · `GET/PATCH/DELETE /collections/{id}` · `POST/DELETE /collections/{id}/items/{recipe_id}` |
| Feed | `GET /feed/following` · `GET /feed/discover` · `GET /feed/trending` |
| Cooking | `PUT /cooking-sessions/{recipe_id}` · `GET /cooking-sessions/{recipe_id}` |
| Notifications | `GET /notifications` · `POST /notifications/read` |
| Reports | `POST /reports` |
| Taxonomy | `GET /categories` · `GET /tags?q=` · `GET /units` · `GET /cuisines` · `GET /ingredients?q=` |
| **Admin** (`/v1/admin`, staff only, all actions audited) | `GET /admin/stats` · `GET/PATCH /admin/users` · `POST /admin/users/{id}/suspend` · `POST /admin/users/{id}/role` · `GET/PATCH /admin/recipes` · `POST /admin/recipes/{id}/hide` · `POST /admin/recipes/{id}/feature` · `GET/PATCH /admin/reports` · `CRUD /admin/taxonomy/*` · `CRUD /admin/feature-flags` · `CRUD /admin/announcements` · `GET /admin/audit-logs` |
| Ops | `GET /healthz` (liveness) · `GET /readyz` (DB and cache) · `GET /metrics` (internal only) |

---

## 7. Client applications

Full feature specs are in **[docs/product-spec.md](docs/product-spec.md)**.

| | Web (`apps/web`) | Mobile (`apps/mobile`) | Admin (`apps/admin`) |
|---|---|---|---|
| Rendering | SSR/ISR for public pages, CSR for the app shell | Native (Flutter) | CSR |
| Auth storage | Access and refresh tokens in httpOnly cookies, set by Server Actions; browser calls go through a same-origin `/api/v1` proxy ([ADR-0008](docs/adr/0008-web-session-bff.md), proposed) | `flutter_secure_storage` | httpOnly cookie, staff-only, MFA required |
| Offline | PWA: read cached recipes, cooking mode for saved recipes | Full offline for saved recipes plus draft editing (Drift), sync queue | Not needed |
| Cooking mode | Wake Lock API, Fullscreen API, Web Notifications for timers | `wakelock_plus`, local notifications, background timers | n/a |
| SEO | JSON-LD `Recipe`, OpenGraph images, sitemap | App links / universal links | `noindex` |
| Distribution | Container or edge hosting | App Store + Google Play via CI (fastlane) | Container behind restricted access |

---

## 8. Non-functional requirements

| Area | Requirement |
|---|---|
| Performance | API p95 < 200 ms for reads and < 400 ms for writes at launch load. Web LCP < 2.5 s on 4G for the recipe page. Mobile cold start < 2 s |
| Availability | 99.9 % monthly for the API (SLO). Error budget policy in [docs/operations.md](docs/operations.md) |
| Security | OWASP ASVS Level 2 as the target. Dependency and container scanning in CI. Secrets only in a secret manager. See [docs/security.md](docs/security.md) |
| Privacy | GDPR-style data export and deletion. Data minimization. Cookie consent for analytics only |
| Accessibility | WCAG 2.2 AA on web and admin. Dynamic type and screen reader support on mobile. Cooking mode passes high-contrast checks |
| Language | Hebrew UI (RTL) at launch. All UI strings externalized. Recipe content in its own language and direction |
| Data safety | Point-in-time recovery (PITR) backups kept for 14 days. Restore drill every quarter. Migrations are backward compatible (expand → migrate → contract) |
| Observability | Every request has a trace ID. Logs are structured JSON with no PII. Dashboards and alerts exist for the SLOs |
| Abuse | Rate limiting per IP and per user. Upload size and type checks. Image EXIF stripping. Spam heuristics on comments |
| Quality | CI gates: lint, types, unit and integration tests. Coverage of at least 80 % on API domain logic. E2E smoke tests for critical flows |

---

## 9. Roadmap: phases, steps, exit criteria

Rough estimates assume 1–2 developers working with AI agents. Within a phase, steps can run in parallel unless they are marked ⛓ (depends on an earlier step).

### Launch track (from Dec 2026)

Phases 0–4 are largely done. What stands between today and a public launch, in order:

| # | Workstream | Status |
|---|---|---|
| L1 | **Design system v2 ("cookbook"):** warm paper, ink and one paprika accent; one light Hebrew sans, Heebo, on a compact scale (body 15 px, headings at weight 500), self-hosted on the web and bundled in the Android app; hairline rules instead of card borders; light, dark and the three cooking themes. Web tokens first, then the Flutter `ThemeData` mirror. Direction: [design canvas](https://claude.ai/artifact/VoJQMwaMtNDWZCWohDVAd2) (owner-only) | In progress |
| L2 | Web redesign, screen by screen on the new tokens: shell and navigation, home, recipe card, recipe page, cooking mode, search, profiles, editor, auth, settings, social widgets | Pending |
| L3 | Admin console MVP (phase 5): staff sign-in with TOTP, moderation queue, users, content, audit log viewer. Needed before opening sign-ups to the public | In progress: moderation queue, audit log and staff two-step sign-in (TOTP) done, with the screens on the website under `/staff` instead of a separate admin app for now. Still to do: users, content and audit log screens |
| L4 | CI: E2E job (2.7), Dependabot policy (`@types/node` follows the Node runtime; TypeScript 7 waits for openapi-typescript) | In progress |
| L5 | Hardening (6.1–6.3): load test, security review, backups with a restore drill, alerting, error reporting | In progress: nightly encrypted backups with an R2 copy and a monthly restore drill (`infra/backup`). Still to do: load test, security review, error reporting, a backup-missing alert |
| L6 | Legal (6.4): terms of service and content policy next to the existing privacy policy | Pending |
| L7 | Production environment (6.6): **owner decisions** on hosting (D1), the production domain on port 443, and a paid email plan (D5) | In progress: deploy workflow from main with backup, health check and rollback (`.github/workflows/deploy.yml`, off until its secrets are set). Waiting for the owner on hosting, domain and email plan |
| L8 | Mobile release (4.7–4.9, 6.8): push, TestFlight and Play | After web launch |

### Phase 0: Foundation (week 1–2)

| # | Step | Output |
|---|---|---|
| 0.1 | Monorepo skeleton: `apps/*`, `packages/*`, `infra/`, `docs/` | ✅ Done in this PR |
| 0.2 | Repo hygiene: README, PLAN, AGENTS, CONTRIBUTING, SECURITY, CODEOWNERS, templates, `.editorconfig`, pre-commit | ✅ Done in this PR |
| 0.3 | Local infra: `docker-compose.yml` (Postgres, Valkey, Mailpit), `.env.example`, `Makefile` | ✅ Done in this PR |
| 0.4 | CI workflow (per-app jobs that run once each app exists) | ✅ Done in this PR |
| 0.5 | Scaffold `apps/api`: uv project, FastAPI app factory, settings (`pydantic-settings`), logging, health endpoints, Alembic, pytest with a test DB, Dockerfile | ✅ Done |
| 0.6 | Scaffold `apps/web` and `apps/admin`: Next.js, Tailwind, ESLint, Prettier, Vitest, Playwright, i18n (en/he RTL) | ✅ `apps/web` done. `apps/admin` will be scaffolded with phase 5 |
| 0.7 | Scaffold `apps/mobile`: Flutter app, flavors (dev/staging/prod), Riverpod, go_router, l10n, `flutter analyze`, tests | ✅ Riverpod, go_router, Hebrew l10n, analyze + tests in `make check`, Dart client generated (`dart-dio`, built_value) via Docker. Flavors pending (one `API_BASE_URL` define for now). Not yet run on a simulator (no Xcode/Android SDK on the build machine) |
| 0.8 ⛓0.5 | OpenAPI pipeline: export `openapi.json`, generate the TS and Dart clients, CI drift check | ✅ OpenAPI + TS client (`@crispai/api-client`) with CI drift check. The Dart client comes with 0.7 |
| 0.9 | Design system v1: color tokens (based on the prototype's brown/mint palette), typography scale, spacing, dark mode. Shared between web (Tailwind tokens) and Flutter (`ThemeData`) | ✅ Web tokens in `apps/web/src/app/globals.css` (light/dark + 3 cooking themes). The Flutter `ThemeData` mirror comes with 0.7 |
| 0.10 | Staging environment provisioned (Terraform), deploy pipeline for API and web | Auto-deploy of `main` to staging |

**Exit:** every app builds, tests and deploys to staging from CI. Clients are generated from the API.

### Phase 1: Accounts and core recipe API (week 3–5)

| # | Step |
|---|---|
| # | Step | Status |
|---|---|---|
| 1.1 | DB schema + migrations: users, auth_identities, refresh_tokens, taxonomy tables, recipes and all child tables (see data-model.md) | ✅ Done. Reference data is synced by `sync-reference-data` |
| 1.2 | Auth: register, login, refresh rotation with reuse detection, logout, email verification, password reset (emails via the worker) | ✅ Done. Worker is a Postgres outbox poller ([ADR-0007](docs/adr/0007-postgres-outbox-worker.md), *proposed*) |
| 1.3 | OAuth: Google and Apple ID-token verification | ✅ Done |
| 1.4 | RBAC dependencies (`require_role`, `require_owner`), rate limiting middleware | ✅ Done: `require_staff(role)` + MFA flag, ownership checks in services, Valkey rate limits |
| 1.5 | Recipe aggregate service: create draft, full-document `PUT` with `If-Match`, validation rules, publish (snapshot revision), archive, soft delete | ✅ Done |
| 1.6 | Ingredient parser (`"2–3 cups flour, sifted"` → structured line), timer detector, unit conversion and scaling. Pure functions with many table-driven tests (en + he) | ✅ Done |
| 1.7 | Media: presigned uploads, upload completion, worker for thumbnails (WebP/AVIF), EXIF stripping, content-type sniffing | ✅ Done (WebP only for now; AVIF is a later optimization) |
| 1.8 | Recipe read endpoints: detail, list by user, `scaled` view | ✅ Done. `scaled` is `GET /recipes/{id}?servings=&system=` |
| 1.9 | Seed data and fixtures (demo users, 30 realistic recipes in en and he) | ✅ 13 recipes (7 he, 6 en), several with sections. More can be added as plain text in `app/seed/recipes.py` |
| 1.10 | API docs pass: every endpoint has a summary, examples and error responses | ✅ Enforced by tests (operation id, summary, auth marker on every route) |

**Exit:** the full recipe lifecycle works via the API with ≥ 80 % domain coverage. Generated clients compile.
**Status:** API side met (296 tests, 94 % coverage). "Generated clients compile" waits on step 0.8 (client packages are created with the web and mobile apps).

**Moved to later phases:**
- `recipes.search_vector` and full-text search → step 2.5.
- Forks → step 3.5.
- Admin-only recipe access → phase 5.

### Phase 2: Web, editor, viewer and cooking mode (week 5–9)

| # | Step | Status |
|---|---|---|
| 2.1 | Auth flows on web (BFF cookie handling), profile pages | ✅ Sign up, sign in, sign out, forgot/reset password, email verification (link + banner), settings (display name, units), session refresh in `proxy.ts`. "Continue with Google" (Google Identity Services, ID token verified by the API; client "Crispi web" in project crispai-517401). Apple later |
| 2.2 | **Recipe viewer:** layout, scaler, ingredient checkboxes (units from user settings), sections, JSON-LD, OG images, print stylesheet | ✅ (Open Graph uses the cover image, with a site card as fallback. Sitemap, robots.txt and profile/site schema: [docs/seo.md](docs/seo.md). Generated OG cards come later) |
| 2.3 | **Recipe editor:** structured form, sections, drag-reorder, paste-to-parse ingredients, timer chips detected from step text, image upload, autosave drafts, conflict handling (412 → merge dialog), preview, publish | ✅ v1: `/new` → `/r/{id}/edit`. Ingredients and steps are edited as text (one per line, `Title:` starts a section) and parsed on save; unchanged lines keep their ids, timers and links. Autosave, cover upload, 412 dialog (keep mine / load theirs), publish, archive, delete. ✅ v2: ingredients and steps are edited one row at a time (default) or as free text (toggle). Rows reorder by drag (mouse and touch) or arrow keys on the handle (Alt+arrow from the field); Enter adds a row, Backspace removes an empty one, a multi-line paste becomes rows. Rows show parse warnings and detected timers from the last save |
| 2.4 | **Cooking mode (web):** fullscreen, Wake Lock (re-acquired on `visibilitychange`), step pager, per-step ingredients, multiple timers with notifications and sound, resume via `cooking-sessions`, high-contrast theme, keyboard shortcuts | ✅ Progress resumes from the device. Cross-device sync needs a `cooking-sessions` API (not built yet) |
| 2.5 | Search page with filters, category pages | ✅ `GET /recipes?q=&category=&cuisine=&diet=&difficulty=&max_minutes=&sort=` (pg_trgm over `recipes.search_text`), `/search` page; categories link to filtered search |
| 2.6 | PWA: manifest, service worker, offline read for saved recipes | ✅ Manifest, and a service worker (`apps/web/public/sw.js`): the signed-in user's Saved recipes (up to 50) are kept with their cooking pages, scripts and images, and open and cook offline. Other pages show `/offline`, which lists what is on the device. Kept pages are dropped on sign-out or when another user signs in |
| 2.7 | Accessibility and RTL audit (axe in CI, manual screen-reader pass) | Axe checks in E2E ✅, RTL lint rule ✅. CI E2E job and manual pass are pending |
| 2.8 | Playwright E2E: sign up → create recipe → publish → open cooking mode → finish | ✅ Read path (profile → recipe → scale → cook → done, resume, axe) and write path (`e2e/create-and-publish.spec.ts`: sign up → verify through Mailpit → create → publish → visible to visitors → cook to the end), on desktop and phone. Needs the worker running locally. The CI E2E job is still pending (2.7) |

**Exit:** a user can create, publish and cook a recipe on the web (Hebrew UI; recipes in any language), on desktop and mobile browsers.

### Phase 3: Social layer (week 9–12)

| # | Step | Status |
|---|---|---|
| 3.1 | Follows, blocks (blocked users are filtered from every query) | ✅ |
| 3.2 | Likes, collections and saves, share links | ✅ Default "Saved" collection + named collections |
| 3.3 | Comments, replies, pinning, author badge, edit window, soft delete | ✅ |
| 3.4 | Ratings and "I cooked this" posts | ✅ |
| 3.5 | Fork (remix) with attribution and a link back | ✅ |
| 3.6 | Feeds: following (fan-out on read at first, cached), discover and trending (scored by a periodic job) | ✅ Fan-out on read; trending is scored in the query (no job yet) |
| 3.7 | Notifications: in-app list, worker fan-out, preferences | ✅ In-app list, written in the same transaction. Preferences ✅ for the in-app channel: `GET/PUT /v1/notifications/settings` (per type; stored in `user_preferences.notification_settings`), toggles on the web settings page. Push and email channels and quiet hours come with push (4.7) |
| 3.8 | Reports endpoint, spam heuristics, rate limits on social writes | ✅ Rate limits, per-hour comment cap for new accounts, deduplicated reports |
| 3.9 | Web UI for all of the above | ✅ v1 (functional; visual polish comes with the UI pass) |

Also done: cross-device `cooking-sessions` API (`GET/PUT/DELETE /cooking-sessions/{recipe_id}`); the web cooking mode still resumes from the device only.

**Exit:** social loops work end to end on web. Abuse protections are in place.

### Phase 4: Mobile app (week 10–16, overlaps with phase 3)

| # | Step | Status |
|---|---|---|
| 4.1 | Auth (email, Google, Apple), secure token storage, refresh interceptor | ✅ Email + password. "Continue with Google" on Android (`google_sign_in`, Credential Manager; the ID token's audience is the web client, `GOOGLE_SERVER_CLIENT_ID`). Android client "Crispi Android (Play signing)" matches Play-signed builds only; debug/upload-key builds need their own Android client. iOS and Apple later |
| 4.2 | Feed, search, recipe viewer (scaler, units, checklist) | ✅ Adaptive: phones (bottom bar) and tablets (rail, multi-column, two-pane recipe) |
| 4.3 | **Cooking mode (mobile):** `wakelock_plus`, immersive full-screen, landscape layout, large type, swipe pager, background-safe timers with local notifications, haptics, resume | ✅ v1 without local notifications (timers alert in-app with sound and haptics, and go to the phone's Clock app on Android). Resume ✅: the current step and running timers are saved on the device and to `/v1/cooking-sessions`; reopening cooking mode continues there (the newer copy wins, offline uses the device copy), with a "start over" action. Local notifications pending (needs `flutter_local_notifications`) |
| 4.4 | Editor (mobile-optimized) with offline drafts in Drift and a sync queue | ✅ v1: new recipe from the profile, edit from the recipe page (owner), drafts list at `/drafts`. Drafts live in Drift (`lib/core/local_db.dart`); every edit is saved on the device and queued. The queue sends a full-document `PUT` with `If-Match`, coalesces edits, retries with backoff when offline, and builds the body the same way as the web editor (text with `Title:` sections, unchanged lines keep their ids). 412 → keep mine / load from server; publish waits in the queue when offline. Ingredients and steps are edited as text (no per-row mode yet); cover upload and the tags/categories/equipment fields are not on mobile yet (kept unchanged on save) |
| 4.5 | Offline library: save recipes for offline use, including images | ✅ Every recipe in the Saved collection is kept on the device (Drift) with its cover image (files keyed by URL without the signature). Synced on sign-in and on opening the Saved tab; saving/unsaving updates it at once. Without a network the recipe page, cooking mode and the Saved tab use the device copy (original quantities: scaling runs on the server). Open: starting the app with no network signs the user out locally, because the session needs `/me` (fix needs a cached profile: auth change, waiting for a decision). **My book** ✅: a device-only recipe book (Drift table `book_recipes`, ids `b_…`) to write, edit, photograph and cook recipes with no account or network, with on-device scaling and timers; "save to my book" copies any cloud recipe with its photo |
| 4.6 | Social: follow, like, save, comment, cooked posts with camera | 🟡 Ratings (tap a star; tap again to clear), comments with replies, badges and delete, "I cooked this" posts with a note, public profiles (`/u/{handle}`) with follow, and an "add to collection" sheet (create a collection inline; Saved goes through the offline library). Pending: cooked-post photos from the camera (needs `image_picker`, waiting for a decision), comment editing and pinning |
| 4.7 | Push notifications (FCM/APNs), deep links and universal links | 🟡 Server side ✅: `/v1/push/devices`, web push (VAPID, RFC 8291) and FCM HTTP v1, per-type push and email choices, quiet hours, one-click email unsubscribe. Web ✅: per-channel settings table, push in this browser (service worker), quiet hours, welcome step after sign-up, `/unsubscribe`, announcements in the list. Android ✅: Firebase Cloud Messaging (the release build reads `google-services.json` from the `ANDROID_GOOGLE_SERVICES_JSON` secret), a switch for this phone and per-type choices in settings, tapped pushes open what they are about, pushes while the app is open show as a toast, sign-out removes the phone first. Keys are optional (infra/deploy/README.md "Push notifications"). Android App Links ✅ (docs/deep-links.md: assetlinks.json on every host, verified links for recipes, profiles, search and more). APNs and iOS universal links pending |
| 4.8 | Crash reporting, analytics consent, accessibility pass (TalkBack/VoiceOver, dynamic type) | 🟡 Automated accessibility pass in `test/a11y/`: every main screen is checked for 48 dp (Android) and 44 pt (iOS) tap targets, labeled tap targets and text contrast in light and dark mode, and lays out at 200 % text. Fixed: 44 dp author links and rating stars (now 48), the bottom bar overflowing at large text. Pending: a manual TalkBack/VoiceOver pass on a device, crash reporting and analytics consent (need an external service: waiting for a decision) |
| 4.9 | Release pipeline: fastlane, TestFlight and Play internal testing | 🟡 Android: manual `mobile-release.yml` workflow (signed AAB → Play track, [docs/release-android.md](docs/release-android.md)). iOS/TestFlight pending |

**Exit:** the app is in TestFlight and Play internal testing with feature parity for the MVP.

### Phase 5: Admin console (week 12–15)

| # | Step |
|---|---|
| 5.1 | Staff auth: separate app and domain, MFA (TOTP) required, session timeout, IP allow-list option |
| 5.2 | Dashboard with KPIs |
| 5.3 | Users: search, detail, role change, suspend or ban, verify creator, impersonation-free "view as" (read-only) | 🟡 Verify creator ✅: members ask at `/settings/verification` (chef or creator badge, proof code in a linked bio), staff approve, reject or revoke at `/staff/verifications`, audited and notified. Android shows the badge. The rest pending |
| 5.4 | Content: recipes and comments listing, hide, restore, feature |
| 5.5 | Moderation queue with SLA timers and resolution workflow |
| 5.6 | Taxonomy CRUD: categories, tags (merge duplicates), units, cuisines, ingredients catalog |
| 5.7 | Feature flags, announcements | Announcements ✅: staff (admin and up) write them at `/staff/announcements` and send to users who opted in, per channel (in-app, push, email), with an audience count per channel, a send-to-myself test and a list of what went out. Feature flags pending |
| 5.8 | Audit log viewer. Every admin endpoint writes `audit_logs` (actor, action, target, diff, IP) |

**Exit:** staff can moderate and manage the platform without database access.

### Phase 6: Hardening and launch (week 16–18)

| # | Step |
|---|---|
| 6.1 | Load test (k6) against the NFR targets, fix hot spots, add indexes |
| 6.2 | Security review: threat model update, dependency audit, pen-test checklist, secret rotation drill |
| 6.3 | Backups and restore drill, runbooks, on-call and alerting |
| 6.4 | Legal: privacy policy, terms of service, cookie policy, app store privacy labels, content policy |
| 6.5 | **Legacy data migration** (section 10), executed on staging, then on production |
| 6.6 | Production environment, DNS, CDN, WAF |
| 6.7 | Beta with invited users → fix → public launch |
| 6.8 | App Store and Play Store submission |

**Exit:** production is live, SLOs are monitored, the stores have approved the app, and legacy users are migrated.

### Phase 7: Post-launch

Work through the *Later* backlog in §3. Start with **AI import** and **shopping lists**, which are the highest-value features.

---

## 10. Migration from the legacy prototype

The prototype in `legacy/nextjs` (Next.js + Kysely + Postgres) has these tables: `account`, `author`, `recipe`, `ingredient`, `step`, `comment`, `category`, `tag`, `equipment`, `recipe_like`, `recipe_category`.

| Legacy | New | Notes |
|---|---|---|
| `account` + `author` | `users` (+ `auth_identities`) | Merge `author.bio` and `verified` into the user. Existing password hashes are re-hashed to Argon2id on first login if the format is compatible; otherwise the user is sent a forced reset email |
| `recipe` | `recipes` | `main_image` → `recipe_media` (cover). `date` → `published_at` |
| `ingredient` (`amount`/`unit` as strings) | `recipe_ingredients` in one default section | Run the new parser. Always keep `raw_text`. Lines that fail to parse are flagged for the author to review |
| `step` | `recipe_steps` in one default section | Run the timer detector |
| `comment` (`author_reply`, `pined`) | `comments` (+ a reply row, `is_pinned`) | |
| `recipe_like` | `likes` | |
| `category` / `tag` / `equipment` | taxonomy tables | Deduplicate by normalized name |
| Images (UploadThing / Firebase) | Object storage | The worker downloads and re-uploads each image, then generates variants |

Steps:
1. Write an idempotent migration script (`apps/api/scripts/migrate_legacy.py`) that is safe to re-run.
2. Dry run on a production snapshot, then produce a report (counts, parse failures).
3. Run it on staging and have someone spot-check in the admin console.
4. Run it on production during the launch window.
5. Keep the legacy database read-only for 90 days, then archive it.
6. Delete `legacy/` from the repository after the migration is signed off.

---

## 11. Risks and mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Ingredient parsing quality (especially Hebrew) | Bad scaling and conversion | Always keep `raw_text`. Show parsed and raw side by side in the editor. Large test corpus. AI-assisted parser later |
| Scope creep (social + editor + 3 clients) | Late launch | Strict MVP list. Phases have exit criteria. Web first, mobile follows |
| API ↔ client drift | Runtime bugs | Generated clients and a CI drift check |
| Spam and abuse on a public UGC platform | Trust, store removal | Moderation queue before launch, rate limits, reports, blocks, new-account limits |
| iOS background timers being killed | Cooking mode trust | Schedule local notifications for timer end instead of relying on the app staying alive |
| Wake Lock not supported in a browser | Screen sleeps | Feature detection, a visible "screen may sleep" hint, and a NoSleep-style fallback video only if needed |
| Single maintainer | Bus factor | Docs, ADRs, AGENTS.md, IaC, runbooks |

---

## 12. Open decisions

Decisions that belong to the owner. Record each one as an ADR once it is made.

| # | Decision | Options | Recommendation |
|---|---|---|---|
| D1 | Cloud and hosting | AWS (ECS Fargate + RDS + S3 + CloudFront) · GCP (Cloud Run + Cloud SQL) · Fly.io / Render + Neon + R2 | **GCP Cloud Run + Cloud SQL + R2** for low operations overhead with room to grow |
| D2 | Web hosting | Vercel · same cloud as the API (container) | Vercel for web (best Next.js support). Admin goes on the same cloud as the API, behind IAP |
| D3 | License | Proprietary · AGPL · MIT | Proprietary (closed) unless you plan to open-source |
| D4 | Product name and domains | Keep "CrispAI" · rename | Renamed to Crispi (קריספי) on 14 Dec 2026. Package name and domains stay |
| D5 | Email provider | Postmark · SES · Resend | ✅ Decided: Resend over SMTP from `crispai@yeudaby.com` (free plan, 100/day) for the beta. Move to a paid plan (Resend Pro or Postmark Basic) before the public launch. Switching is config only |
| D6 | Analytics | PostHog · Plausible · none | PostHog (self-hostable, product analytics + feature flags) |
| D8 | Require a verified email to publish | Always · only once email works · never (rely on moderation and rate limits) | ✅ Decided: always. On again on the VPS now that email works (D5) |
| D7 | Default locale and measurement system | he + metric · en + metric | ✅ Decided: Hebrew-only UI, recipe language per recipe, units from each user's settings (default metric) |

---

## 13. Success metrics

| Metric | Launch + 3 months target |
|---|---|
| Registered users | 2,000 |
| Weekly active cooks (opened cooking mode) | 30 % of WAU |
| Recipes published | 1,500 |
| Median time to publish (editor) | < 5 min |
| D30 retention | > 20 % |
| Crash-free sessions (mobile) | > 99.5 % |
| API SLO | 99.9 % met |
