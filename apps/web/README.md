# CrispAI Web

The public web app: profiles, the recipe viewer and **cooking mode**. The editor, sign-in, search and the PWA come next (see [PLAN.md](../../PLAN.md), Phase 2).

## Run locally
```bash
# from the repo root: API + data first
make infra-up api-migrate api-seed
make api-dev                       # http://localhost:8000
pnpm install
pnpm --filter web dev              # http://localhost:3000  ->  /he/@noa_cooks, /en/@sam_bakes
```

| Command | What |
|---|---|
| `pnpm --filter web test` | Vitest unit + component tests |
| `make web-e2e` | Playwright E2E (needs the API with seed data and the dev server) |
| `pnpm --filter web lint` / `typecheck` / `build` | as in CI |

## Routes
| Path | Page |
|---|---|
| `/{he,en}` | Home |
| `/{locale}/@{handle}` | Public profile + recipes |
| `/{locale}/r/{id}-{slug}` | Recipe viewer (SSR, JSON-LD; old slugs 308-redirect) |
| `/{locale}/r/{id}-{slug}/cook?servings=&system=` | Cooking mode (no site chrome, `noindex`) |

## Structure
```
src/
├── app/[locale]/(site)/   # pages with the site header
├── app/[locale]/(cook)/   # full-screen cooking mode
├── features/
│   ├── recipe/            # viewer, scaling hook, JSON-LD, URL params
│   ├── cooking/           # cooking mode: input mapping, session, prefs, wake lock, fullscreen
│   └── timers/            # timer model (pure), hook, tray, alarm
├── i18n/                  # next-intl routing (he default, RTL), navigation helpers
├── lib/                   # env, API clients, localStorage store
├── proxy.ts               # locale routing (Next 16 "proxy", formerly middleware)
└── test/                  # fixtures, render helpers
messages/{en,he}.json      # all UI strings
```

Agent rules: [AGENTS.md](AGENTS.md)
