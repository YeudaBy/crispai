# Changelog

All notable changes to this project are documented here. Entries are generated from [Conventional Commits](https://www.conventionalcommits.org/) at release time. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]
### Added
- Web accounts (PLAN 2.1): sign up, sign in, sign out, forgot/reset password, email verification, settings (display name, units). Sessions use httpOnly cookies and a same-origin API proxy (ADR-0008, proposed). Signed-in readers see recipes in their own units.
- Monorepo foundation: README, PLAN, AGENTS, architecture and product docs, ADRs 0001–0006, conventions, security and operations docs.
- Local infrastructure (`docker-compose.yml`), `Makefile`, `.env.example`, pre-commit, CI workflow, GitHub templates.
- API scaffold (`apps/api`): FastAPI app factory, typed settings, structured JSON logging, RFC 9457 Problem Details errors, request-id / security-header / body-limit middleware, async SQLAlchemy + Alembic (extensions migration), `/healthz` + `/readyz`, CLI with `export-openapi`, committed `openapi.json`, Dockerfile, test suite against real Postgres.
- Phase 1 core API: accounts and auth (password, Google, Apple), rotating refresh tokens with reuse detection, email verification and reset, rate limits, staff guard. Recipe aggregate (create, versioned full-document save, publish with revisions, archive, visibility, delete), scaling and unit conversion, ingredient and timer parsing (en + he), image uploads with processing, taxonomy endpoints, demo seed data.
- Web app (`apps/web`): Next.js 16, Hebrew-only UI (RTL; recipes keep their own language), design tokens with dark mode, public profiles, the recipe viewer (scaling, sections, checklist, timers, JSON-LD, print; units from user settings) and **cooking mode** (wake lock, large type, tap/swipe/keyboard navigation, concurrent timers with alarms, resume, high-contrast theme).
- `@crispai/api-client`: TypeScript client generated from the OpenAPI contract.
### Changed
- The product is now called Crispi (קריספי in Hebrew text): app name, site, emails, push texts, legal pages, Play listing and graphics, and the link preview image. The Android package name, domains and internal identifiers stay as they were.
- The original Next.js prototype moved to `legacy/nextjs/` until it is migrated.
