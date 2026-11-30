/**
 * Session cookies (ADR-0008). Both tokens live in httpOnly cookies that only the Next.js
 * server reads, so page JavaScript can never see or leak them.
 */
import type { AuthResult } from "@crispai/api-client";

import { SITE_URL } from "@/lib/env";

export const ACCESS_COOKIE = "crispai_at";
export const REFRESH_COOKIE = "crispai_rt";

/** Treat the access token as expired a little early, so it never dies mid-request. */
const ACCESS_SAFETY_SECONDS = 30;

interface CookieOptions {
  httpOnly: true;
  secure: boolean;
  sameSite: "lax";
  path: "/";
  maxAge?: number;
  expires?: Date;
}

/** The subset of Next's cookie stores (request, response, `cookies()`) that we write to. */
export interface CookieWriter {
  set(name: string, value: string, options: CookieOptions): unknown;
  delete(name: string): unknown;
}

const base = {
  httpOnly: true,
  // Plain http is only for local development.
  secure: SITE_URL.startsWith("https://"),
  sameSite: "lax",
  path: "/",
} as const;

export function accessCookieMaxAge(expiresIn: number): number {
  return Math.max(expiresIn - ACCESS_SAFETY_SECONDS, 1);
}

export function writeSession(
  store: CookieWriter,
  result: Pick<AuthResult, "access_token" | "expires_in" | "refresh_token" | "refresh_expires_at">,
) {
  store.set(ACCESS_COOKIE, result.access_token, {
    ...base,
    maxAge: accessCookieMaxAge(result.expires_in),
  });
  store.set(REFRESH_COOKIE, result.refresh_token, {
    ...base,
    expires: new Date(result.refresh_expires_at),
  });
}

export function clearSession(store: CookieWriter) {
  store.delete(ACCESS_COOKIE);
  store.delete(REFRESH_COOKIE);
}
