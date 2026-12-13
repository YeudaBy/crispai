import { appOrigins } from "@/lib/hosts";

/**
 * Cookie-authenticated writes must come from our own pages (CSRF defence beyond SameSite). Our
 * pages are the app's origin and its aliases (SITE_ALIASES, such as staging on the same server).
 */
export function isSameOrigin(
  request: Request,
  siteOrigins: string | string[] = appOrigins(),
): boolean {
  const origin = request.headers.get("origin");
  const allowed = Array.isArray(siteOrigins) ? siteOrigins : [siteOrigins];
  if (origin) return allowed.includes(origin) || origin === new URL(request.url).origin;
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
