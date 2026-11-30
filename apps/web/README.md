# CrispAI Web

The public web app: accounts, profiles, the recipe viewer and **cooking mode**. The editor, search and the PWA come next (see [PLAN.md](../../PLAN.md), Phase 2).

## Run locally
```bash
# from the repo root: API + data first
make infra-up api-migrate api-seed
make api-dev                       # http://localhost:8000
                                   # E2E signs in many times: run the API with RATE_LIMIT_ENABLED=false
pnpm install
pnpm --filter web dev              # http://localhost:3000  ->  /@noa_cooks, /@sam_bakes
                                   # demo sign-in: noa@demo.crispai.app / crispai-demo-password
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
| `/login`, `/register` | Sign in / sign up (`?next=` returns to a same-site path) |
| `/forgot-password`, `/reset-password?token=` | Password reset (links from the email) |
| `/verify-email?token=` | Email verification (link from the email) |
| `/settings` | Display name and units (signed in) |
| `/api/v1/*` | Same-origin API proxy for browser code; adds the user's token |

## Sessions ([ADR-0008](../../docs/adr/0008-web-session-bff.md))
Both tokens live in httpOnly cookies that page JavaScript never sees. Auth forms are Server Actions (`features/auth/actions.ts`). `src/proxy.ts` refreshes an expired access token before each request. Server Components act as the user via `lib/session/server.ts` (`getViewer()`, `serverApi()`). Client code calls `browserApi`, which goes through `/api/v1`.

Units (metric/imperial) are not chosen on the page. The API converts to the signed-in reader's settings; anonymous readers see the recipe as written.

## Structure
```
src/
├── app/(site)/            # pages with the site header
├── app/(cook)/            # full-screen cooking mode
├── features/
│   ├── auth/              # sign-in/up/reset forms, Server Actions, error mapping
│   ├── settings/          # settings form + actions
│   ├── recipe/            # viewer, scaling hook, JSON-LD, URL params
│   ├── cooking/           # cooking mode: input mapping, session, prefs, wake lock, fullscreen
│   └── timers/            # timer model (pure), hook, tray, alarm
├── i18n/                  # next-intl request config (Hebrew only, no locale routing)
├── lib/                   # env, API clients, session (cookies, refresh, origin), localStorage store
├── proxy.ts               # session refresh before every request
└── test/                  # fixtures, render helpers
messages/he.json           # all UI strings (Hebrew only for now)
```

Agent rules: [AGENTS.md](AGENTS.md)
