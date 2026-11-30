import { SITE_URL } from "@/lib/env";

const SITE_ORIGIN = new URL(SITE_URL).origin;

/** Cookie-authenticated writes must come from our own pages (CSRF defence beyond SameSite). */
export function isSameOrigin(request: Request, siteOrigin = SITE_ORIGIN): boolean {
  const origin = request.headers.get("origin");
  if (origin) return origin === siteOrigin || origin === new URL(request.url).origin;
  return request.headers.get("sec-fetch-site") === "same-origin";
}

/**
 * Where to go after signing in. Only same-site paths are allowed, so `?next=` can never send
 * someone to another site (open redirect).
 */
export function safeNextPath(value: unknown, fallback = "/"): string {
  if (typeof value !== "string" || !value.startsWith("/")) return fallback;
  if (value.startsWith("//") || value.startsWith("/\\") || /[\r\n\t]/.test(value)) return fallback;
  return value;
}
