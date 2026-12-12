import { SITE_URL } from "@/lib/env";

/**
 * Which hosts this web app answers on (infra/deploy/README.md "Hosts"). Read at request time, so
 * one image serves either layout:
 *
 * - `SITE_URL` (baked in): the app itself, for example https://app.crispai.yeudaby.com.
 * - `LANDING_HOST` (optional): a host whose root shows the page about the project. Its other
 *   paths redirect into the app; Caddy keeps /v1 and /media answering there for older Android
 *   builds. Unset, the about page stays at /about on the app host.
 * - `SITE_ALIASES` (optional): more hosts that serve this same app, such as staging while staging
 *   and production share a server. Their pages say noindex.
 */
export interface HostLayout {
  /** `https:` or `http:`, taken from SITE_URL. */
  protocol: string;
  /** SITE_URL's origin, such as https://app.crispai.yeudaby.com. */
  appOrigin: string;
  appHost: string;
  landingHost: string | null;
  aliasHosts: string[];
}

type Env = Record<string, string | undefined>;

function hostList(value: string | undefined): string[] {
  return (value ?? "")
    .split(/[\s,]+/)
    .map((host) => normalizeHost(host))
    .filter((host): host is string => host !== null);
}

/** A Host header or host setting, lower-cased, without a port or scheme. */
export function normalizeHost(value: string | null | undefined): string | null {
  if (!value) return null;
  const host = value
    .trim()
    .toLowerCase()
    .replace(/^https?:\/\//, "")
    .replace(/\/.*$/, "")
    .replace(/:\d+$/, "");
  return host || null;
}

export function hostLayout(env: Env = process.env, siteUrl: string = SITE_URL): HostLayout {
  const site = new URL(siteUrl);
  const appHost = site.hostname.toLowerCase();
  const landing = hostList(env.LANDING_HOST)[0] ?? null;
  return {
    protocol: site.protocol,
    appOrigin: site.origin,
    appHost,
    landingHost: landing && landing !== appHost ? landing : null,
    aliasHosts: hostList(env.SITE_ALIASES).filter((host) => host !== appHost && host !== landing),
  };
}

/** The landing page's address, or null when the about page lives at /about on the app host. */
export function landingUrl(layout: HostLayout = hostLayout()): string | null {
  return layout.landingHost ? `${layout.protocol}//${layout.landingHost}/` : null;
}

/** Where links to the page about the project point. */
export function aboutHref(layout: HostLayout = hostLayout()): string {
  return landingUrl(layout) ?? "/about";
}

/**
 * The origin to put in front of app paths on the landing page: the app's own origin when the
 * landing page has a host of its own, otherwise "" (plain relative links).
 */
export function appOriginForLanding(layout: HostLayout = hostLayout()): string {
  return layout.landingHost ? layout.appOrigin : "";
}

/** Origins whose pages may make cookie-authenticated writes: the app and its aliases. */
export function appOrigins(layout: HostLayout = hostLayout()): string[] {
  return [layout.appOrigin, ...layout.aliasHosts.map((host) => `${layout.protocol}//${host}`)];
}

export type HostRoute =
  | { kind: "pass"; noindex: boolean }
  | { kind: "rewrite"; pathname: string }
  | { kind: "redirect"; url: string };

/** A file such as /icon.svg or /manifest.webmanifest: served on every host as it is. */
const FILE_PATH = /\/[^/]+\.[a-z0-9]+$/i;

/**
 * What the proxy does with a request, given the Host it came in on. Pure, so it is easy to test.
 */
export function routeByHost(
  hostHeader: string | null,
  pathname: string,
  search: string,
  layout: HostLayout,
): HostRoute {
  const host = normalizeHost(hostHeader);
  const landing = landingUrl(layout);
  if (landing && host === layout.landingHost) {
    if (pathname === "/") return { kind: "rewrite", pathname: "/about" };
    if (pathname === "/about") return { kind: "redirect", url: landing };
    if (FILE_PATH.test(pathname)) return { kind: "pass", noindex: false };
    // Everything else belongs to the app: old links to recipes and profiles keep working.
    return { kind: "redirect", url: new URL(pathname + search, layout.appOrigin).toString() };
  }
  if (landing && pathname === "/about") return { kind: "redirect", url: landing };
  return { kind: "pass", noindex: host !== null && layout.aliasHosts.includes(host) };
}

/** True when this request came in on the landing host. */
export function isLandingHost(
  hostHeader: string | null,
  layout: HostLayout = hostLayout(),
): boolean {
  return layout.landingHost !== null && normalizeHost(hostHeader) === layout.landingHost;
}

/**
 * A link from the landing page into the app: absolute when the landing page has a host of its
 * own (a relative "/" there would be the landing page again), otherwise the path as it is.
 */
export function appHref(path: string, layout: HostLayout = hostLayout()): string {
  const origin = appOriginForLanding(layout);
  return origin ? `${origin}${path}` : path;
}
