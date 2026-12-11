/** Public API origin (browser). Server components may use a private address instead. */
export const PUBLIC_API_URL = process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:8000";
export const SERVER_API_URL = process.env.API_INTERNAL_URL ?? PUBLIC_API_URL;
export const SITE_URL = process.env.NEXT_PUBLIC_SITE_URL ?? "http://localhost:3000";
/**
 * Google Identity Services web client ID (public, not a secret). Read at request time on the
 * server, so one image works for any environment. Empty hides "Continue with Google".
 */
export const GOOGLE_WEB_CLIENT_ID = process.env.GOOGLE_WEB_CLIENT_ID ?? "";
