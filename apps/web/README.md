# CrispAI Web

The public web app: profiles, the recipe viewer and **cooking mode**. The editor, sign-in, search and the PWA come next (see [PLAN.md](../../PLAN.md), Phase 2).

## Run locally
```bash
# from the repo root: API + data first
make infra-up api-migrate api-seed
make api-dev                       # http://localhost:8000
pnpm install
pnpm --filter web dev              # http://localhost:3000  ->  /@noa_cooks, /@sam_bakes
```

| Command | What |
|---|---|
| `pnpm --filter web test` | Vitest unit + component tests |
| `make web-e2e` | Playwright E2E (needs the API with seed data and the dev server) |
| `pnpm --filter web lint` / `typecheck` / `build` | as in CI |

## Routes
| Path | Page |
|---|---|
| `/` | Home |
| `/@{handle}` | Public profile + recipes |
| `/r/{id}-{slug}` | Recipe viewer (SSR, JSON-LD; old slugs 308-redirect) |
| `/r/{id}-{slug}/cook?servings=` | Cooking mode (no site chrome, `noindex`) |

Units (metric/imperial) are not chosen on the page. The API converts to the signed-in reader's settings; anonymous readers see the recipe as written.

## Structure
```
src/
├── app/(site)/            # pages with the site header
├── app/(cook)/            # full-screen cooking mode
├── features/
│   ├── recipe/            # viewer, scaling hook, JSON-LD, URL params
│   ├── cooking/           # cooking mode: input mapping, session, prefs, wake lock, fullscreen
│   └── timers/            # timer model (pure), hook, tray, alarm
├── i18n/                  # next-intl request config (Hebrew only, no locale routing)
├── lib/                   # env, API clients, localStorage store, text direction
└── test/                  # fixtures, render helpers
messages/he.json           # all UI strings (Hebrew only for now)
```

Agent rules: [AGENTS.md](AGENTS.md)
