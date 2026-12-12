# Architecture

## 1. System context

```
 Cooks (browser) ──▶ Web (Next.js, SSR) ─┐
 Cooks (iOS/Android) ──▶ Mobile (Flutter) ─┼──HTTPS──▶ API (FastAPI) ──▶ PostgreSQL
 Staff ──▶ Admin (Next.js) ────────────────┘               │  │  └──────▶ Valkey (cache, rate limits, broker)
                                                          │  └─────────▶ Object storage (S3/R2) ──▶ CDN
                                                          └─ outbox ──▶ Worker (python -m app.worker)
                                                                          ├─▶ Email provider
                                                                          ├─▶ FCM / APNs (push)
                                                                          └─▶ Object storage (image variants)
 External: Google / Apple OAuth, Sentry, OpenTelemetry collector
```

## 2. API service (`apps/api`)

### Layering

```
app/
├── main.py              # create_app(): middleware, routers, lifespan
├── core/                # settings, logging, security (jwt, hashing), errors, ids, i18n
├── db/                  # engine, session, base model, naming conventions
├── modules/             # one package per bounded context
│   ├── auth/
│   ├── users/
│   ├── recipes/
│   │   ├── router.py        # HTTP only: parse, call service, return schema
│   │   ├── schemas.py       # Pydantic request/response models (the contract)
│   │   ├── service.py       # use-cases, transactions, authorization
│   │   ├── repository.py    # SQLAlchemy queries
│   │   ├── models.py        # ORM tables
│   │   ├── domain/          # pure logic: scaling, units, parsing (no I/O)
│   │   └── jobs.py          # background job handlers for this module (@job)
│   ├── media/  social/  feed/  search/  notifications/  moderation/  taxonomy/
│   └── admin/               # /v1/admin routers that reuse other modules' services
├── worker.py            # background worker entrypoint
└── cli.py               # typer commands: seed, create-superuser, migrate-legacy
```

**Dependency direction:** `router → service → repository → models`. `domain/` is pure and every layer may import it. Routers never touch the ORM. Services never return ORM objects across a module boundary; they return domain objects or schemas. Modules talk to each other only through the other module's `service` functions.

### Request lifecycle
1. Middleware: request ID, structured access log, CORS, GZip, security headers, body size limit.
2. Rate limiter (backed by Valkey, keyed per IP and per user per route class).
3. Auth dependency: verifies the JWT access token and loads `CurrentUser` (cached briefly).
4. Router validates input with Pydantic, then calls the service.
5. Service runs within **one transaction per request** (`async with session.begin()`), enforces authorization, writes data, and enqueues jobs **after commit** (transactional outbox pattern: `outbox` rows are drained by the worker, so no job is lost if the broker is down).
6. Errors are mapped to RFC 9457 `application/problem+json`.

### Caching
- **Valkey response cache** (`app/core/cache.py`, `RESPONSE_CACHE_SECONDS`, default 60, 0 = off). Only answers that are the same for every signed-out visitor: a recipe page with no `servings`/`system`, and the public lists (`/feed/discover`, `/feed/trending`, `/recipes` search). A cached recipe is served only after one small query confirms its version, status, visibility, moderation state and `updated_at` are unchanged, so an edit, archive, delete or moderation action shows at once; counts (likes, saves) may lag by up to the TTL. Lists live for half the TTL and are invalidated together by a generation counter that recipe writes bump. Keys carry a fingerprint of the response schemas, so a deploy that changes their shape starts afresh. Everything fails open if Valkey is down. Valkey's own `maxmemory` + `allkeys-lru` bounds memory (a recipe page is about 7 KB, a list page about 14 KB).
- **Media** is immutable per key (a new photo gets a new media id), so photo sizes and step clips are served with `Cache-Control: public, max-age=31536000, immutable`, from local disk or from R2 (set on upload).
- **Clients** pick the smallest photo size that fills the space on screen (`thumb` 320, `md` 800, `lg` 1600). The Android app keeps photos in a size-capped disk cache.

### Background jobs
Jobs are rows in the `outbox` table, written in the same transaction as the change they belong to. The worker claims due rows with `FOR UPDATE SKIP LOCKED`, so it is safe to run several workers. Failures retry with exponential backoff, up to 8 attempts. See [ADR-0007](adr/0007-postgres-outbox-worker.md) (proposed). It amends the Celery choice in ADR-0003 until throughput or scheduling needs justify a broker.

| Job | Status |
|---|---|
| `email.send` (verification, password reset) | ✅ |
| `media.process` (validate, re-encode WebP variants, strip EXIF/GPS, blurhash) | ✅ |
| Housekeeping, hourly in the worker loop (`users/retention.py`): purge accounts deleted over 30 days ago with their image files, delete refresh tokens 7 days after expiry | ✅ |
| notification fan-out, counter reconciliation, trending score, digest | Later phases |

All jobs are **idempotent** and safe to retry. Their payloads hold ids, never ORM objects.

## 3. Web (`apps/web`)
- Next.js App Router. Public recipe and profile pages use **SSR with ISR** (revalidated on recipe update via an on-demand revalidation webhook from the API).
- Data: the generated `@crispai/api-client` package plus TanStack Query for client-side state. Server Components call the API directly with a server-side fetch.
- Auth: a small BFF in route handlers (`/api/auth/*`) stores the refresh token in an **httpOnly, Secure, SameSite=Lax cookie**. The access token lives only in memory. CSRF is protected by SameSite plus a double-submit token on BFF mutations.
- Cooking mode is a client-only route (`/r/[id]/cook`) using the Wake Lock, Fullscreen, Notifications and Web Audio APIs.
- PWA: a service worker (Serwist) caches saved recipes for offline reading and cooking.

## 4. Mobile (`apps/mobile`)
- Feature-first structure (`lib/features/<feature>/{data,domain,presentation}`), Riverpod for state and DI, go_router for navigation and deep links.
- API: the generated Dart client (dio) with an auth interceptor that refreshes tokens in a single flight.
- Offline: Drift (SQLite) caches saved recipes, drafts and the sync queue. A repository pattern decides between local and remote data.
- Cooking mode: `wakelock_plus`, `flutter_local_notifications` (timer alarms scheduled at their end times), immersive system UI, haptics.
- Flavors: `dev`, `staging`, `prod`, each with its own bundle id, icon badge and API URL (`--dart-define-from-file`).

## 5. Admin (`apps/admin`)
- Next.js CSR app, deployed separately on its own domain with a restricted CORS origin.
- It uses only `/v1/admin/*` and the shared read endpoints. Staff JWTs carry an `amr: ["mfa"]` claim that the API requires on admin routes.
- Data grid views use server-side pagination, sorting and filtering.

## 6. Contract pipeline

```
Pydantic schemas ──▶ FastAPI ──▶ apps/api/openapi.json (committed)
                                     ├──▶ packages/api-client-ts   (openapi-typescript + openapi-fetch)
                                     └──▶ apps/mobile/lib/api/generated (openapi-generator dart-dio)
```
`make gen-clients` runs the whole chain. CI regenerates it and fails on `git diff`.

**Breaking changes:** removing or renaming fields, or tightening validation, requires a new API version (`/v2`) **or** an expand/contract rollout. Mobile apps in the field cannot be force-updated instantly, so `/v1` must stay compatible with mobile versions released in the last 6 months. The API returns `X-Min-App-Version`, and the app shows an update prompt when it falls below that version.

## 7. Environments

| Env | Purpose | Data | Deploy |
|---|---|---|---|
| local | Development | Seed data | `make dev` |
| preview | Per-PR web preview (optional) | Uses staging API | On PR |
| staging | Integration, QA, store review builds | Synthetic plus an anonymized snapshot | Auto on merge to `main` |
| production | Live | Real | Manual promotion of a tagged release |

Configuration follows the 12-factor approach: everything comes from environment variables, validated at startup by `pydantic-settings`. If a required setting is missing, the app fails fast.

## 8. Scaling path (do this only when metrics show it is needed)
1. Read replica for feeds and search. (Hot anonymous recipe documents are already cached in Valkey: see Caching.)
2. Move search to Meilisearch or OpenSearch, kept in sync through outbox events.
3. Fan-out-on-write for followed feeds, but only for very large followings.
4. Separate the media worker pool and put a CDN in front of image transforms.
