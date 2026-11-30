# CrispAI task runner. `make help` lists targets.
# Targets skip apps that have not been scaffolded yet, so this works from day one.

SHELL := /bin/bash
.DEFAULT_GOAL := help

API    := apps/api
WEB    := apps/web
ADMIN  := apps/admin
MOBILE := apps/mobile

HAS_API    := $(wildcard $(API)/pyproject.toml)
HAS_WEB    := $(wildcard $(WEB)/package.json)
HAS_ADMIN  := $(wildcard $(ADMIN)/package.json)
HAS_MOBILE := $(wildcard $(MOBILE)/pubspec.yaml)
HAS_PNPM   := $(wildcard pnpm-workspace.yaml)

skip = @echo "skip: $(1) not scaffolded yet"

.PHONY: help
help: ## Show this help
	@grep -hE '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) | sort | \
	  awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'

# ── Infrastructure ────────────────────────────────────────────────
.PHONY: infra-up infra-down infra-reset
infra-up: ## Start Postgres, Valkey, Mailpit
	docker compose up -d --wait
infra-down: ## Stop local infrastructure
	docker compose down
infra-reset: ## Stop infrastructure AND delete local data volumes
	docker compose down -v

# ── Setup ─────────────────────────────────────────────────────────
.PHONY: setup
setup: ## Install dependencies for every scaffolded app
ifneq ($(HAS_API),)
	cd $(API) && uv sync
endif
ifneq ($(HAS_PNPM),)
	corepack enable && pnpm install
endif
ifneq ($(HAS_MOBILE),)
	cd $(MOBILE) && flutter pub get
endif
	@command -v pre-commit >/dev/null && pre-commit install || echo "hint: install pre-commit (uv tool install pre-commit)"

# ── API ───────────────────────────────────────────────────────────
.PHONY: api-dev api-worker api-migrate api-seed api-keys api-lint api-typecheck api-test
ifneq ($(HAS_API),)
api-dev: ## Run API with reload on :8000
	cd $(API) && uv run fastapi dev app/asgi.py --port 8000
api-worker: ## Run the background job worker (outbox: emails, media processing)
	cd $(API) && uv run python -m app.worker
api-migrate: ## Apply DB migrations + sync reference data (units, categories…)
	cd $(API) && uv run alembic upgrade head && uv run python -m app.cli sync-reference-data
api-seed: ## Load demo data (added in PLAN step 1.9)
	@cd $(API) && uv run python -m app.cli --help | grep -q " seed " \
	  && uv run python -m app.cli seed || echo "skip: seed command not implemented yet"
api-keys: ## Generate local JWT signing key
	mkdir -p .data/keys && openssl genpkey -algorithm ed25519 -out .data/keys/jwt_ed25519.pem
api-lint: ## Lint + format check API
	cd $(API) && uv run ruff check . && uv run ruff format --check .
api-typecheck: ## mypy
	cd $(API) && uv run mypy app tests
api-test: ## API tests
	cd $(API) && uv run pytest
else
api-dev api-worker api-migrate api-seed api-keys api-lint api-typecheck api-test:
	$(call skip,$(API))
endif

# ── Web / Admin (pnpm + turbo) ────────────────────────────────────
.PHONY: web-dev admin-dev web-e2e ts-lint ts-typecheck ts-test
ifneq ($(HAS_PNPM),)
web-dev: ## Run web on :3000
	pnpm --filter web dev
admin-dev: ## Run admin on :3001
	pnpm --filter admin dev
web-e2e: ## Playwright E2E against running API (seeded) + web dev server
	cd $(WEB) && E2E_BASE_URL=http://localhost:3000 pnpm exec playwright test --trace off
ts-lint: ## Lint TS packages + Prettier check
	pnpm turbo lint && pnpm format:check
ts-typecheck: ## Typecheck TS packages
	pnpm turbo typecheck
ts-test: ## Test TS packages
	pnpm turbo test
else
web-dev admin-dev web-e2e ts-lint ts-typecheck ts-test:
	$(call skip,TypeScript workspace)
endif

# ── Mobile ────────────────────────────────────────────────────────
.PHONY: mobile-lint mobile-test
ifneq ($(HAS_MOBILE),)
mobile-lint: ## flutter analyze + format check
	cd $(MOBILE) && flutter analyze && dart format --line-length 100 --set-exit-if-changed lib test
mobile-test: ## Flutter tests
	cd $(MOBILE) && flutter test
else
mobile-lint mobile-test:
	$(call skip,$(MOBILE))
endif

# ── Contract ──────────────────────────────────────────────────────
.PHONY: gen-clients
gen-clients: ## Export OpenAPI and regenerate TS + Dart clients
ifneq ($(HAS_API),)
	cd $(API) && uv run python -m app.cli export-openapi --out openapi.json
endif
ifneq ($(wildcard packages/api-client-ts/package.json),)
	pnpm --filter @crispai/api-client generate
endif
ifneq ($(HAS_MOBILE),)
	cd $(MOBILE) && ./tool/generate_api_client.sh
endif

# ── Aggregates ────────────────────────────────────────────────────
.PHONY: dev lint typecheck test check
dev: ## Run API + web + admin (needs `make infra-up`)
	@$(MAKE) -j3 api-dev web-dev admin-dev
lint: api-lint ts-lint mobile-lint ## Run all linters
typecheck: api-typecheck ts-typecheck ## Run all type checkers
test: api-test ts-test mobile-test ## Run all tests
check: lint typecheck test ## Everything CI runs (except E2E)
