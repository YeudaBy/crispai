# Crispi API

The REST API (FastAPI + Pydantic v2) behind every Crispi client, plus its background worker.

## Run locally
```bash
# from the repo root
cp .env.example .env
make infra-up          # Postgres + Valkey + Mailpit (Docker)
make setup             # uv sync
make api-keys          # local JWT signing key (optional: an ephemeral one is used otherwise)
make api-migrate       # alembic upgrade head + sync reference data (units, categories…)
make api-seed          # demo users + 12 recipes (password: crispai-demo-password)
make api-dev           # http://localhost:8000  (interactive docs: /docs)
make api-worker        # background jobs: emails (see Mailpit at :8025), image processing
```

## Posting test content to a server
`app/tools/post_content.py` signs in as accounts that already exist and posts recipes,
photos, forks, follows, likes, saves, ratings, comments and replies, "I cooked this" posts
and reports, all through the public API. It never touches the database, and no content
lives in the repo: you write a JSON plan when you need one and pass it in.

```bash
export DANA_PASSWORD=...   # passwords come from the environment, or you're asked for them
uv run python -m app.tools.post_content plan.json --base-url https://crispai.example --check
uv run python -m app.tools.post_content plan.json --base-url https://crispai.example
```

```json
{
  "accounts": {
    "dana": {"login": "dana@example.com", "password_env": "DANA_PASSWORD"},
    "avi": {"login": "avi_cohen"}
  },
  "steps": [
    {"as": "dana", "do": "recipe", "ref": "shak", "cover": "photos/shakshuka.jpg",
     "recipe": {"title": "שקשוקה", "language": "he", "step_sections": [...]}},
    {"as": "avi", "do": "follow", "user": "dana_levi"},
    {"as": "avi", "do": "like", "recipe": "shak"},
    {"as": "avi", "do": "rate", "recipe": "shak", "stars": 5},
    {"as": "avi", "do": "comment", "recipe": "shak", "ref": "q", "body": "כמה חריף?"},
    {"as": "dana", "do": "comment", "recipe": "shak", "reply_to": "q", "body": "קצת"},
    {"as": "avi", "do": "cooked", "recipe": "shak", "note": "יצא מעולה", "photo": "https://..."},
    {"as": "avi", "do": "fork", "recipe": "shak"},
    {"as": "dana", "do": "report", "target": "comment", "id": "q", "reason": "spam"}
  ]
}
```

- `recipe` is the body of `POST /v1/recipes`. It is published as public unless the step
  says `"publish": false` or sets `visibility`.
- `ref` names what a step creates, so later steps can point at it. `recipe`, `reply_to`
  and a report's `id` take a ref or an existing id. Users are named by handle.
- `cover` and `photo` take a file path (relative to the plan) or an https URL, and go
  through the normal upload and processing path, so the API worker must be running.
- Actions: `recipe`, `fork`, `follow`, `like`, `save`, `rate`, `comment`, `cooked`,
  `report` (`target`: `recipe`, `comment`, `cooked_post` or `user`).
- `--check` only validates the plan. Without `--yes` it asks before posting. Steps run in
  order and the run stops at the first failure; the steps it already posted are listed.

### Clearing test content and daily traffic

Two more tools work the same way, through the public API as existing accounts:

- `app/tools/clear_recipes.py ACCOUNTS.json` deletes everything recipe-related the listed
  accounts posted: their recipes (drafts and forks too, which hides the comments, cooked posts,
  likes and ratings on them), their own collections, and their comments, cooked posts, likes,
  saves and ratings on other people's recipes. Accounts and follows stay. The accounts file is a
  plan's `accounts` object.
- `app/tools/daily_traffic.py DATA_DIR` uses the site as those accounts: it browses, posts
  recipes from a pool (then members' own versions and forks of them), and leaves likes, saves,
  ratings, comments, replies, cooked posts and follows. Most recipes get a cover, many get a few
  step photos, most cooked posts get a photo, and recipes it posted earlier without photos are
  edited by their authors to add them. `DATA_DIR` holds `accounts.json`, `pool.json` and the
  `state.json` it writes, so nothing is posted twice. It does nothing on Shabbat. On staging a
  timer runs it; see [infra/traffic](../../infra/traffic/README.md).

```json
{
  "recipes": [
    {"key": "shakshuka", "author": "dana", "kind": "cooked",
     "categories": ["breakfast"], "cuisine": "israeli",
     "photos": [{"url": "https://upload.wikimedia.org/...", "alt": "שקשוקה במחבת",
                 "credit": "צילום: Joe Mahoney, CC BY 2.0, https://commons.wikimedia.org/wiki/File:..."}],
     "recipe": {"title": "שקשוקה", "language": "he", "step_sections": [...]}}
  ],
  "comments": {"he": {"baked": [["כמה זמן זה נשמר?", "יומיים בקופסה סגורה"]],
                      "cooked": [...], "fresh": [...]},
               "en": [["Made this last night!", null]]},
  "cooked_notes": {"he": {"cooked": ["הכנתי לשבת"]}, "en": ["Doubled it."]},
  "replies": {"he": ["תודה!"], "en": ["Thanks!"]},
  "cooked_photos": {"shakshuka": [{"url": "https://...", "alt": "..."}]}
}
```

- `categories` and `cuisine` are slugs; the tool looks up their ids. The first of `photos` is
  the usual cover; the others go on steps and cooked posts. Every photo needs a `credit`, and
  the credits of the photos a recipe uses are added to the end of its description. An older
  pool's single `cover`, `alt` and `credit` still work.
- `app/tools/traffic_pool.py CONTENT.py OUT.json` builds such a pool with freely licensed
  photos from Wikidata and Wikimedia Commons; `infra/traffic/build-pool.sh` runs it on staging.
- A comment is `[comment, the author's answer or null]`. When the author answers a comment
  from the pool, the answer comes from the same pair; otherwise from `replies`.

### Staging traffic

`app/tools/traffic_bot.py` keeps the test server lively with no data of its own. It signs in
as the test accounts and does what members do, through the public API only: reads feeds and
searches, posts new recipes, likes, saves, rates, comments, answers comments on its own
recipes, posts "I cooked this", follows, and adds photos to its recipes that have none. It
reads back from the API everything it needs (who posted what, what's already liked), so it
keeps no state, and it deletes the members' oldest recipes past `--keep` (600).

- Each recipe is written fresh by Claude Haiku 5.5 in the member's voice (their profile's name
  and bio), from a random category, cuisine and occasion, avoiding titles already on the site.
  Comments, replies and cooked notes are written in one request per run. A run costs about
  one cent; a day about $0.07.
- Photos are searched at run time on Wikimedia Commons (Openverse when Commons has none), free
  licences only (CC0, CC BY, CC BY-SA, public domain), and their credits end the description.
- It does nothing on Shabbat (Friday 15:00 to the end of Saturday, Israel time).

The `Staging traffic` workflow (`.github/workflows/staging-traffic.yml`) runs it every two
hours in the daytime. It uses the GitHub environment `staging-traffic`, whose secrets are
`ANTHROPIC_API_KEY` and each account's password (`MICHAL_PASSWORD`, `AVI_PASSWORD`,
`SHIRA_PASSWORD`, `YOSSI_PASSWORD`, `DANA_PASSWORD`, `OMER_PASSWORD`, `HANNAH_PASSWORD`). Set
one with `gh secret set NAME --env staging-traffic --repo YeudaBy/crispai`, which asks for the
value. To run it by hand:

```bash
ANTHROPIC_API_KEY=... MICHAL_PASSWORD=... uv run python -m app.tools.traffic_bot \
  --base-url https://staging.example --accounts michal_bakes=MICHAL_PASSWORD,...
```

## Layout
```
app/
├── main.py            # create_app(): middleware, error handlers, routers, lifespan
├── asgi.py            # server entrypoint (uvicorn app.asgi:app)
├── worker.py          # background worker entrypoint (python -m app.worker)
├── cli.py             # export-openapi · sync-reference-data · seed
├── core/              # config, logging, errors (RFC 9457), middleware, auth deps,
│                      # rate limits, pagination, security (passwords, tokens), ids, clock
├── db/                # declarative base + mixins, async session dependency
├── modules/
│   ├── auth/          # register, login, OAuth, refresh, verification, reset
│   ├── users/         # /me, public profiles, handles, avatars
│   ├── recipes/       # aggregate service, serializers, router
│   │   └── domain/    # pure logic: units, quantities, ingredient & timer parsers, scaling
│   ├── media/         # uploads, storage drivers (local/S3), image processing job
│   ├── taxonomy/      # units, categories, cuisines, dietary flags, tags
│   ├── emails/        # templates (en/he) and SMTP sender
│   ├── jobs/          # transactional outbox + worker loop
│   └── health/        # /healthz, /readyz
├── seed/              # demo data (local/test)
└── tools/             # post_content, clear_recipes, traffic_bot, daily_traffic, traffic_pool: test content via the API
migrations/            # Alembic (async); file names YYYYMMDD_HHMM_<slug>.py
tests/                 # unit/ (pure) · db/ (models, worker, seed) · api/ (HTTP + real Postgres)
openapi.json           # committed contract, regenerated by `make gen-clients`
```

## Endpoints
The full contract is in [`openapi.json`](openapi.json), and interactive docs are at `/docs`.

| Area | Endpoints |
|---|---|
| Auth | `POST /v1/auth/register` · `login` · `oauth/{google,apple}` · `refresh` · `logout` · `verify-email` · `verify-email/resend` · `password/forgot` · `password/reset` |
| Me | `GET/PATCH/DELETE /v1/me` · `POST /v1/me/password` · `DELETE /v1/me/sessions` · `GET /v1/me/recipes` |
| Users | `GET /v1/users/{handle}` · `GET /v1/users/{handle}/recipes` |
| Recipes | `POST /v1/recipes` · `GET/PUT/DELETE /v1/recipes/{id}` (`?servings=&system=` to scale) · `POST …/publish` · `POST …/archive` · `PUT …/visibility` · `GET …/revisions[/{n}]` |
| Parsing | `POST /v1/parse/ingredients` · `POST /v1/parse/timers` |
| Media | `POST /v1/media/uploads` · `POST /v1/media/{id}/complete` · `GET /v1/media/{id}` |
| Taxonomy | `GET /v1/units` · `categories` · `cuisines` · `dietary-flags` · `tags?q=` |
| Ops | `GET /healthz` · `GET /readyz` |

### Saving a recipe (editor flow)
1. `POST /v1/recipes` with `{"title": "…"}` creates a private draft. Keep `version` from the response (also in `ETag`).
2. `PUT /v1/recipes/{id}` with the whole document and `If-Match: "<version>"`.
   - Existing children keep their `id`. New ones can use `tmp_…` ids, and steps can reference them in `ingredient_ids`. The response maps them in `id_map`.
   - `412 version_conflict` means the recipe was saved elsewhere. Reload it and merge.
3. `POST /v1/recipes/{id}/publish` requires a verified email. Each publish stores a revision.

## Tests
Tests need Postgres and Redis. By default they use `crispai_test` on `localhost:5432` and Redis DB 15. You can override these with `TEST_DATABASE_URL` and `TEST_REDIS_URL`. Each test runs in a transaction that is rolled back afterwards.
```bash
make api-test                 # or: cd apps/api && uv run pytest
uv run pytest --cov=app       # coverage (traces SQLAlchemy greenlets)
```

## Container
```bash
docker build -f infra/docker/api.Dockerfile apps/api -t crispai-api
docker run --rm -p 8000:8000 --env-file .env crispai-api                                  # API
docker run --rm --env-file .env crispai-api python -m app.worker                          # worker
docker run --rm --env-file .env crispai-api sh -c "alembic upgrade head && python -m app.cli sync-reference-data"
```

Conventions: [docs/api-guidelines.md](../../docs/api-guidelines.md) · Agent rules: [AGENTS.md](AGENTS.md)
