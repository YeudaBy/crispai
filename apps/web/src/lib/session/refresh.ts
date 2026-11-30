import { type AuthResult, createApiClient } from "@crispai/api-client";

import { SERVER_API_URL } from "@/lib/env";

/**
 * Refresh tokens are single-use and the API ends the whole session when one is presented
 * twice. A page load can fire several requests at once (document, RSC payloads, prefetches),
 * all carrying the same expired access cookie, so concurrent refreshes of the same token on
 * this server share one API call, and the result is kept briefly for requests that arrive
 * just after. Separate server instances do not share this; see ADR-0008.
 */
const REUSE_WINDOW_MS = 20_000;

type Outcome = { ok: true; result: AuthResult } | { ok: false; status: number };

const recent = new Map<string, { at: number; outcome: Promise<Outcome> }>();

function prune(now: number) {
  for (const [token, entry] of recent) {
    if (now - entry.at > REUSE_WINDOW_MS) recent.delete(token);
  }
}

async function callRefresh(refreshToken: string, fetchImpl?: typeof fetch): Promise<Outcome> {
  const api = createApiClient({
    baseUrl: SERVER_API_URL,
    ...(fetchImpl ? { fetch: fetchImpl } : {}),
  });
  const response = await api.POST("/v1/auth/refresh", {
    body: { refresh_token: refreshToken },
  });
  if (response.data) return { ok: true, result: response.data };
  return { ok: false, status: response.response.status };
}

export function refreshSession(
  refreshToken: string,
  options: { now?: number; fetch?: typeof fetch } = {},
): Promise<Outcome> {
  const now = options.now ?? Date.now();
  prune(now);
  const existing = recent.get(refreshToken);
  if (existing) return existing.outcome;
  const outcome = callRefresh(refreshToken, options.fetch).catch((): Outcome => ({
    ok: false,
    status: 503,
  }));
  recent.set(refreshToken, { at: now, outcome });
  // Network failures should not be remembered: the next request may succeed.
  void outcome.then((o) => {
    if (!o.ok && o.status >= 500) recent.delete(refreshToken);
  });
  return outcome;
}

/** Test hook. */
export function resetRefreshCache() {
  recent.clear();
}
