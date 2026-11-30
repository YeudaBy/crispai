# ADR-0008: Web sessions: both tokens in httpOnly cookies, BFF proxy

- **Status:** Proposed (needs owner approval: it touches token handling)
- **Date:** 2026-11-30
- **Amends:** ADR-0005 (web token storage), PLAN "Auth storage" row

## Context
The plan kept the refresh token in an httpOnly cookie and the access token in browser memory. In practice that has two problems:

1. **Server rendering cannot act as the user.** Recipe pages are server-rendered, and units come from the reader's settings. With the access token only in browser memory, the server renders the recipe as written, and the browser then re-fetches it and swaps grams for cups after the page appears.
2. **Any script on the page can read an in-memory token.** That includes an XSS payload.

## Decision
The access token and the refresh token are both stored in `httpOnly`, `SameSite=Lax` cookies (`Secure` on https). They are set and read only by the Next.js server:

- **Sign-in, sign-up, sign-out and password reset run as Server Actions** (`features/auth/actions.ts`). They call the API and write the cookies. Tokens are never returned to the page. Next.js checks the `Origin` of every Server Action.
- **`src/proxy.ts`** runs before every request. If the access cookie (lifetime 15 min minus 30 s) is gone but the refresh cookie is still there, it rotates the pair before the page renders. A 401 or 403 from the API clears both cookies. Any other failure (API down, rate limited) keeps them, so a later request can try again.
- **Server Components** call the API with the access token from the cookie (`lib/session/server.ts`). They use `no-store` when signed in; anonymous reads stay cached.
- **Browser code** calls `/api/v1/*`, a same-origin proxy that adds `Authorization: Bearer` from the cookie. It refuses `/api/v1/auth/*`, and it refuses writes whose `Origin` (or `Sec-Fetch-Site`) is not our own site.

**Refresh races.** Refresh tokens are single-use, and the API revokes the whole session family if a token is reused (ADR-0005). A page load can send several requests at once with the same expired access cookie. Each server instance therefore shares one refresh call per token and keeps the result for 20 s (`lib/session/refresh.ts`).

## Alternatives considered
| Option | Pros | Cons |
|---|---|---|
| Access token in memory (the original plan) | No proxy hop for browser calls | Server rendering is anonymous (units flash); XSS can read the token |
| Server-side session store (Valkey) holding the tokens | Only an opaque session id in the cookie; one refresh per session across instances | Another stateful dependency for the web tier |
| **Both tokens in httpOnly cookies + BFF** (chosen) | No token reachable from JS; SSR acts as the user; stateless web tier | Cookie auth needs CSRF defence (SameSite + Origin checks); one extra hop for browser API calls |

## Consequences
- **Several web instances:** two instances can still refresh the same token at the same instant, which ends that session (the user signs in again). If this shows up in production, choose one fix: add a short grace window for reuse in the API (an auth change), use sticky sessions, or move to the session-store alternative.
- **Rate limits and client IPs:** the API sees the web server as the client for calls made on the server. The BFF forwards `X-Forwarded-For`, but production must run uvicorn with `--proxy-headers --forwarded-allow-ips=<web and load balancer addresses>`, or every user shares one per-IP auth limit. This is a deployment change, not yet made.
- **Signed-in pages are rendered per request** (no ISR). Anonymous API reads keep their 60 s cache.
- **Mobile is unchanged.** It uses `flutter_secure_storage` and calls the API directly.
