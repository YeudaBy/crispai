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
See [README.md](README.md#structure). Route groups: `app/(site)` for pages with the header, `app/(cook)` for full-screen cooking mode. `src/proxy.ts` (Next 16's name for middleware) refreshes the session before each request.

## Rules
- **Server Components by default.** Add `"use client"` only for interactivity. Public recipe and profile pages must be SSR or ISR and must emit JSON-LD.
- **API types come only from `@crispai/api-client`.** Never define DTOs by hand.
- **RTL:** use logical Tailwind utilities only (`ms-*`, `pe-*`, `start-*`, `text-start`). Icons that imply direction (arrows, chevrons) flip in RTL.
- **Accessibility:** use semantic HTML first. Every interactive element is reachable by keyboard and has a visible focus style. jsx-a11y must pass, and Playwright tests include axe checks.
- **Cooking mode** (`features/cooking`): keep wake-lock, fullscreen, notification and audio logic in hooks (`useWakeLock`, `useTimers`) with unit tests. Re-acquire the wake lock on `visibilitychange`. Persist timers as `{started_at, duration}`, never as a ticking counter.
- **Editor** (`features/editor`): autosave is debounced, uses `If-Match`, and handles 412 with the merge dialog. Never drop user input when a request fails; keep a local draft in IndexedDB until the server acknowledges it.
- Every UI string goes through `next-intl` and lives in `messages/he.json`. The UI is Hebrew-only: no other locales, no locale routing. Recipe content renders with `lang={recipe.language}` and `dir={textDirection(recipe.language)}`.
- **Sessions (ADR-0008):** never put a token where page JavaScript can read it, and never return one from a Server Action. Browser code calls the API only through `browserApi` (`/api/v1` proxy). Server code acts as the user with `serverApi()` / `getViewer()`. Redirect targets from the URL go through `safeNextPath`.
- Units are never chosen in the UI. The API applies the reader's `measurement_system` setting.
- Images use `next/image` with blurhash placeholders.
- **Per-viewer state in localStorage** (checklists, timers, cooking session and preferences) goes through `src/lib/local-store.ts`, which uses `useSyncExternalStore`. Do not read localStorage in `useState` initializers or copy it into state from an effect; the React Compiler lint rules reject both, and they cause hydration flicker.
- Keep logic pure and unit-tested (`features/*/model.ts`, `input.ts`, `session.ts`). Components wire it together.
- The React Compiler lint rules (`react-hooks/*`) are errors. Fix the cause: no mutation during render, no refs read during render, use `useEffectEvent` for effect callbacks.
- Decimals arrive from the API as strings (`"4.000"`). Use `cleanNumber` / `Number()` for display and math. Never display the raw value.

<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.

<!-- END:nextjs-agent-rules -->
