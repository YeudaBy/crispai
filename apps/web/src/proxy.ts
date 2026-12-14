import { type NextRequest, NextResponse } from "next/server";

import { hostLayout, routeByHost } from "@/lib/hosts";
import { ACCESS_COOKIE, REFRESH_COOKIE, clearSession, writeSession } from "@/lib/session/cookies";
import { refreshSession } from "@/lib/session/refresh";

/**
 * Sends each host to its part of the site (the landing page or the app, lib/hosts.ts), then
 * keeps the session alive (ADR-0008): when the short-lived access cookie has expired but the
 * refresh cookie is still there, rotate the pair before the page or API proxy runs, so every
 * Server Component and `/api/v1` call in this request sees a valid access token.
 */
export async function proxy(request: NextRequest) {
  // Which host the request came in on decides whether this is the landing page or the app
  // (lib/hosts.ts). With no LANDING_HOST set every request passes straight through.
  const route = routeByHost(
    request.headers.get("host"),
    request.nextUrl.pathname,
    request.nextUrl.search,
    hostLayout(),
  );
  if (route.kind === "redirect") return NextResponse.redirect(route.url, 308);
  if (route.kind === "rewrite") {
    const url = request.nextUrl.clone();
    url.pathname = route.pathname;
    return NextResponse.rewrite(url);
  }
  const response = await keepSessionAlive(request);
  if (route.noindex) response.headers.set("X-Robots-Tag", "noindex, nofollow");
  return response;
}

async function keepSessionAlive(request: NextRequest): Promise<NextResponse> {
  const refreshToken = request.cookies.get(REFRESH_COOKIE)?.value;
  if (request.cookies.has(ACCESS_COOKIE) || !refreshToken) return NextResponse.next();

  const outcome = await refreshSession(refreshToken);
  if (outcome.ok) {
    request.cookies.set(ACCESS_COOKIE, outcome.result.access_token);
    request.cookies.set(REFRESH_COOKIE, outcome.result.refresh_token);
    const response = NextResponse.next({ request: { headers: request.headers } });
    writeSession(response.cookies, outcome.result);
    return response;
  }
  // 401/403: the session is over (expired, revoked, reused, suspended). Anything else
  // (API down, rate limited) keeps the cookie so a later request can try again.
  if (outcome.status !== 401 && outcome.status !== 403) return NextResponse.next();
  request.cookies.delete(REFRESH_COOKIE);
  const response = NextResponse.next({ request: { headers: request.headers } });
  clearSession(response.cookies);
  return response;
}

export const config = {
  // Everything except build assets, static files and /.well-known (assetlinks.json must answer
  // the same on every host, with no redirect).
  matcher: [
    "/((?!_next/static|_next/image|\\.well-known/|favicon\\.ico|.*\\.(?:png|jpg|jpeg|svg|webp|ico|txt|xml)$).*)",
  ],
};
