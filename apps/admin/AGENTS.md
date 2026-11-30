# AGENTS.md: `apps/admin`

The staff console: Next.js + TypeScript + Tailwind + TanStack Query/Table. Read the [root AGENTS.md](../../AGENTS.md) first.

## Commands
```bash
pnpm --filter admin dev        # :3001
pnpm --filter admin lint && pnpm --filter admin typecheck && pnpm --filter admin test
```

## Rules
- This app calls only `/v1/admin/*` plus the shared read endpoints, through `@crispai/api-client`.
- **Never** rely on hiding UI for security. The API enforces roles. The UI only reflects them, by hiding actions the user cannot perform.
- Every destructive or user-affecting action has a confirmation dialog that asks for a **reason**, which is sent to the API and stored in the audit log.
- Personal data (emails, IP addresses) is masked by default. Revealing it calls the API, which writes an audit entry.
- Data grids use server-side pagination, sorting and filtering, with the grid state stored in URL search params so views are shareable.
- The app sets `noindex`, uses a strict CSP, and has no third-party scripts (no analytics in admin).
- Use the same design tokens as web, at a denser size. English-only UI is acceptable at first. Content previews must render RTL correctly.
