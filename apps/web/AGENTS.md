# AGENTS.md: `apps/web`

The public web app: Next.js (App Router) + TypeScript + Tailwind + TanStack Query. Read the [root AGENTS.md](../../AGENTS.md) first.

## Commands (from the repo root)
```bash
pnpm --filter web dev          # :3000
pnpm --filter web lint
pnpm --filter web typecheck
pnpm --filter web test         # vitest
pnpm --filter web e2e          # playwright (needs API + infra running)
```

## Structure
```
src/
├── app/[locale]/            # routes; (public) SSR pages, (app) authenticated area
│   └── r/[id]/cook/         # cooking mode (client-only)
├── features/<feature>/      # components, hooks, utils per feature (editor, viewer, cooking, feed…)
├── components/ui/           # design-system primitives
├── lib/api/                 # wrappers around @crispai/api-client (never edit generated code)
├── lib/auth/                # BFF session helpers
└── messages/{en,he}.json    # i18n
```

## Rules
- **Server Components by default.** Add `"use client"` only for interactivity. Public recipe and profile pages must be SSR or ISR and must emit JSON-LD.
- **API types come only from `@crispai/api-client`.** Never define DTOs by hand.
- **RTL:** use logical Tailwind utilities only (`ms-*`, `pe-*`, `start-*`, `text-start`). Icons that imply direction (arrows, chevrons) flip in RTL.
- **Accessibility:** use semantic HTML first. Every interactive element is reachable by keyboard and has a visible focus style. jsx-a11y must pass, and Playwright tests include axe checks.
- **Cooking mode** (`features/cooking`): keep wake-lock, fullscreen, notification and audio logic in hooks (`useWakeLock`, `useTimers`) with unit tests. Re-acquire the wake lock on `visibilitychange`. Persist timers as `{started_at, duration}`, never as a ticking counter.
- **Editor** (`features/editor`): autosave is debounced, uses `If-Match`, and handles 412 with the merge dialog. Never drop user input when a request fails; keep a local draft in IndexedDB until the server acknowledges it.
- Every string goes through `next-intl`. Add the key to **both** `en.json` and `he.json`.
- Images use `next/image` with blurhash placeholders.

<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.

<!-- END:nextjs-agent-rules -->
