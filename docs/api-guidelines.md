# REST API guidelines

Every endpoint in `apps/api` follows these rules. Reviewers check them, so please read them.

## URLs and methods
- Base path is `/v1`. Admin endpoints are under `/v1/admin`.
- Resources are plural nouns in kebab-case: `/recipes`, `/cooking-sessions`. Nesting goes at most one level deep: `/recipes/{id}/comments`.
- Ids are UUIDv7 strings. Users are also addressable by handle where it is natural (`/users/{handle}`).
- Methods: `GET` reads, `POST` creates or runs an action, `PUT` replaces a whole resource, `PATCH` does a partial update (JSON Merge Patch), `DELETE` removes.
- Actions that are not CRUD are sub-resources: `POST /recipes/{id}/publish`. Toggles use `POST`/`DELETE` on the sub-resource: `POST /recipes/{id}/like` and `DELETE /recipes/{id}/like`.

## Payloads
- JSON with **snake_case** field names. Pydantic models use `model_config = ConfigDict(extra="forbid")` on inputs.
- Timestamps are RFC 3339 in UTC (`2026-11-30T10:00:00Z`). Durations are integer seconds or minutes, with the unit in the field name (`duration_seconds`).
- Quantities are sent as JSON numbers (decimals serialized as numbers with at most 3 decimal places).
- Absent and `null` are different in `PATCH`. In responses, optional fields are always present, set to `null` when they have no value.
- Request and response models are separate classes (`RecipeCreate`, `RecipeUpdate`, `RecipeRead`, `RecipeSummary`). Never return ORM models directly.
- Responses include **viewer-relative state** in a `viewer` object (`liked`, `saved`, `can_edit`), so clients do not need extra calls.

## Status codes
| Code | When |
|---|---|
| 200 | Successful read or update with a body |
| 201 | Created. Includes a `Location` header |
| 202 | Accepted for async processing (e.g. data export) |
| 204 | Success with no body (e.g. `DELETE`, unlike) |
| 400 | Malformed request |
| 401 | Missing or invalid authentication |
| 403 | Authenticated but not allowed |
| 404 | Not found, **or hidden from this user** (do not leak existence) |
| 409 | Conflict with current state (handle taken, already published) |
| 412 | `If-Match` version mismatch |
| 413 | Payload too large |
| 415 | Unsupported media type |
| 422 | Validation failed |
| 428 | `If-Match` required but missing |
| 429 | Rate limited. Includes a `Retry-After` header |
| 500/503 | Server error or dependency down |

## Errors: RFC 9457 Problem Details
```json
{
  "type": "https://crispai.app/problems/validation-error",
  "title": "Validation failed",
  "status": 422,
  "detail": "2 fields are invalid.",
  "instance": "/v1/recipes/0193…",
  "code": "validation_error",
  "request_id": "01JD…",
  "errors": [
    { "loc": ["body", "title"], "code": "too_short", "message": "Title must be at least 3 characters.", "ctx": { "min_length": 3 } }
  ]
}
```
- `code` is a stable, machine-readable string. Clients translate on the basis of `code`, never `title`.
- Never include stack traces, SQL or internal ids of other users in error responses.

## Pagination, filtering, sorting
- **Cursor pagination** everywhere: `?limit=20&cursor=<opaque>`. The response looks like `{ "items": [...], "next_cursor": "..." | null }`. `limit` defaults to 20, and the maximum is 100.
- Filters are plain query params: `?category=breakfast&max_total_minutes=30&diet=vegan&diet=gluten_free`. Repeat a param to pass several values.
- Sorting: `?sort=-published_at` (a leading `-` means descending). Only documented fields are accepted.
- Admin grids may use `?page=&page_size=` offset pagination, because staff tools need total counts.

## Concurrency and idempotency
- Mutable aggregates (recipes, collections, profiles) return `ETag: "<version>"`. A `PUT` or `PATCH` on a recipe **requires** `If-Match`. On a mismatch the API returns 412 with the current version in the body.
- `POST` requests that create resources or trigger side effects accept an `Idempotency-Key` header (a UUID). The API replays the stored response for 24 hours.

## Auth
- `Authorization: Bearer <access_token>` (a JWT, 15 min lifetime, signed with EdDSA, with `kid` rotation).
- Public reads work without auth. With auth, responses include `viewer` state.
- Each route declares exactly one auth dependency: `public`, `optional_user`, `current_user`, `verified_user`, or `require_staff(role)`.

## Versioning and deprecation
- Changes that only add things (new fields, endpoints, enum values *in responses*) are allowed in `/v1`. Clients must ignore unknown fields and tolerate unknown enum values.
- Breaking changes need a new version or an expand/contract rollout. A deprecated endpoint returns `Deprecation` and `Sunset` headers and is removed no earlier than 6 months later.

## Rate limits (defaults)
| Class | Limit |
|---|---|
| Auth (login, register, reset) | 10 per minute per IP, 5 per minute per account |
| Writes (social) | 60 per minute per user |
| Writes (recipes, media) | 30 per minute per user |
| Reads | 600 per minute per user or IP |
Responses include `RateLimit-Limit`, `RateLimit-Remaining` and `RateLimit-Reset` headers.

## Documentation
- Every route has `summary`, `description`, `response_model`, documented error `responses`, and an `operation_id` written as `<module>_<action>` (e.g. `recipes_publish`). Generated client method names come from the operation id, so they must be stable.
- Schemas carry `Field(description=..., examples=[...])`.
- Tag routes by module so `/docs` groups them.
