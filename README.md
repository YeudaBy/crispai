# CrispAI

**A social network for recipes, and a kitchen tool you actually cook from.**

CrispAI lets people write, share, discover and cook recipes. It has three parts:

1. **Social layer:** follow cooks, like, save, comment, rate, post "I cooked this" photos, and fork (remix) other people's recipes.
2. **Recipe editor:** a structured editor. Ingredients, steps, timers, sections and servings are real data, not a blob of text. Every recipe can be scaled, converted between units, and checked off while you cook.
3. **Cooking mode:** one tap turns any recipe into a kitchen display. You get large type, one step at a time, the screen stays awake, timers are built in, an ingredient checklist, and controls you can use with messy hands.

> **Status:** re-platforming. The original Next.js prototype lives in [`legacy/nextjs`](legacy/nextjs) and will be migrated. The new platform is being built according to [`PLAN.md`](PLAN.md).

---

## Platform at a glance

| Component | Path | Stack | Audience |
|---|---|---|---|
| REST API | [`apps/api`](apps/api) | Python 3.13 · FastAPI · Pydantic v2 · SQLAlchemy 2 · PostgreSQL | All clients |
| Worker | [`apps/api`](apps/api) (`python -m app.worker`) | Postgres outbox (see ADR-0007) | Background jobs |
| Web app | [`apps/web`](apps/web) | Next.js (App Router) · TypeScript · Tailwind · TanStack Query | Cooks (browser) |
| Mobile app | [`apps/mobile`](apps/mobile) | Flutter · Riverpod · go_router · Drift | Cooks (iOS / Android) |
| Admin console | [`apps/admin`](apps/admin) | Next.js · TypeScript · TanStack Table | Staff / moderators |
| TS API client | [`packages/api-client-ts`](packages/api-client-ts) | Generated from OpenAPI | web, admin |
| Infra | [`infra`](infra) | Docker · Terraform | DevOps |
| Docs | [`docs`](docs) | Markdown · ADRs | Everyone |

```
            ┌──────────────┐   ┌──────────────┐   ┌──────────────┐
            │  Web (Next)  │   │ Mobile (Flut)│   │ Admin (Next) │
            └──────┬───────┘   └──────┬───────┘   └──────┬───────┘
                   │   HTTPS / JSON  (OpenAPI contract)   │
                   └──────────────┬───┴───────────────────┘
                          ┌───────▼────────┐        ┌────────────┐
                          │  FastAPI (API) │──jobs─▶│   Worker   │
                          └──┬─────┬─────┬─┘        └─────┬──────┘
                             │     │     │                │
                      ┌──────▼┐ ┌──▼───┐ ┌▼─────────────┐ │
                      │Postgres│ │Valkey│ │Object storage│◀┘
                      └────────┘ └──────┘ │  (S3) + CDN  │
                                          └──────────────┘
```

The **OpenAPI schema produced by the API is the single source of truth** for every client. Clients use generated code. Nobody writes API types by hand. See [`docs/architecture.md`](docs/architecture.md).

---

## Repository layout

```
.
├── apps/
│   ├── api/            # FastAPI service + background worker
│   ├── web/            # Public web app (SSR for SEO)
│   ├── admin/          # Internal management console
│   └── mobile/         # Flutter app (iOS + Android)
├── packages/
│   └── api-client-ts/  # Generated TypeScript client (do not edit by hand)
├── infra/              # Dockerfiles, Terraform, deployment manifests
├── docs/               # Architecture, specs, conventions, ADRs
├── legacy/nextjs/      # Original prototype, read-only, kept for migration
├── AGENTS.md           # Instructions for AI coding agents (and humans)
├── PLAN.md             # The build plan: scope, data, phases, steps
└── docker-compose.yml  # Local infrastructure (Postgres, Valkey, Mailpit)
```

---

## Getting started (local development)

### Prerequisites

| Tool | Version | Used by |
|---|---|---|
| Docker + Docker Compose | recent | Local infrastructure |
| [uv](https://docs.astral.sh/uv/) | latest | API (Python toolchain + deps) |
| Python | 3.13 (installed by `uv`) | API |
| Node.js | 24 LTS | web, admin, TS client |
| pnpm | 10.x (via `corepack enable`) | web, admin, TS client |
| Flutter | latest stable | mobile |
| make | any | Task runner |

### First run

```bash
cp .env.example .env          # local defaults, never commit real secrets
make infra-up                 # Postgres, Valkey, Mailpit
make setup                    # install deps for every app that exists
make api-migrate              # apply DB migrations
make api-seed                 # demo users + recipes
make dev                      # API + web + admin with hot reload
```

| Service | URL |
|---|---|
| API | http://localhost:8000 (docs at `/docs`, schema at `/openapi.json`) |
| Web | http://localhost:3000 |
| Admin | http://localhost:3001 |
| Mailpit (dev email inbox) | http://localhost:8025 |

To run the mobile app against the local API: `cd apps/mobile && flutter run --dart-define-from-file=env/local.json`.

Run `make help` to see all tasks.

---

## Documentation

| Doc | What it covers |
|---|---|
| [PLAN.md](PLAN.md) | Scope, data model summary, phased roadmap, exit criteria, open decisions |
| [AGENTS.md](AGENTS.md) | Rules for AI agents and contributors working in this repo |
| [docs/architecture.md](docs/architecture.md) | System design, components, data flow, environments |
| [docs/data-model.md](docs/data-model.md) | Full entity and field definitions |
| [docs/product-spec.md](docs/product-spec.md) | Features: social, editor, viewer, **cooking mode**, admin |
| [docs/api-guidelines.md](docs/api-guidelines.md) | REST conventions: URLs, errors, pagination, versioning |
| [docs/conventions.md](docs/conventions.md) | Code style, git workflow, testing, naming per language |
| [docs/security.md](docs/security.md) | Auth, threat model, privacy, compliance |
| [docs/google-sign-in.md](docs/google-sign-in.md) | Google sign-in: Cloud project, consent screen branding, logo, leaving Testing |
| [docs/operations.md](docs/operations.md) | Environments, deployment, observability, backups, incidents |
| [docs/adr/](docs/adr) | Architecture Decision Records |
| [CONTRIBUTING.md](CONTRIBUTING.md) | How to contribute |
| [SECURITY.md](SECURITY.md) | Reporting vulnerabilities |

---

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) and [docs/conventions.md](docs/conventions.md). The short version:

- Branch from `main` and use [Conventional Commits](https://www.conventionalcommits.org/).
- Keep each PR focused on one thing.
- CI must be green: lint, typecheck, tests, and the OpenAPI drift check.
- Any API change ships with its regenerated clients in the same PR.

## License

Not chosen yet. See *Open decisions* in [PLAN.md](PLAN.md#12-open-decisions). Until a license is added, all rights are reserved by the repository owner.
