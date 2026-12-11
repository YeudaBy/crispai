import { describe, expect, it } from "vitest";

import {
  aboutHref,
  appHref,
  appOrigins,
  hostLayout,
  isLandingHost,
  landingUrl,
  normalizeHost,
  routeByHost,
} from "./hosts";

const SITE = "https://app.crispai.yeudaby.com";
const split = hostLayout(
  { LANDING_HOST: "crispai.yeudaby.com", SITE_ALIASES: "staging.crispai.yeudaby.com" },
  SITE,
);
const single = hostLayout({}, "https://crispai.yeudaby.com");

describe("hostLayout", () => {
  it("reads the landing host and aliases, without ports, schemes or repeats of the app host", () => {
    const layout = hostLayout(
      {
        LANDING_HOST: " https://Crispai.yeudaby.com ",
        SITE_ALIASES: "staging.crispai.yeudaby.com:443, app.crispai.yeudaby.com",
      },
      SITE,
    );
    expect(layout).toEqual({
      protocol: "https:",
      appOrigin: SITE,
      appHost: "app.crispai.yeudaby.com",
      landingHost: "crispai.yeudaby.com",
      aliasHosts: ["staging.crispai.yeudaby.com"],
    });
  });

  it("has no landing host when it is unset or the same as the app", () => {
    expect(single.landingHost).toBeNull();
    expect(hostLayout({ LANDING_HOST: "app.crispai.yeudaby.com" }, SITE).landingHost).toBeNull();
  });

  it("normalizes Host headers", () => {
    expect(normalizeHost("App.Crispai.Yeudaby.com:443")).toBe("app.crispai.yeudaby.com");
    expect(normalizeHost("")).toBeNull();
    expect(normalizeHost(null)).toBeNull();
  });
});

describe("links", () => {
  it("point at the landing host when there is one", () => {
    expect(landingUrl(split)).toBe("https://crispai.yeudaby.com/");
    expect(aboutHref(split)).toBe("https://crispai.yeudaby.com/");
    expect(appHref("/recipes", split)).toBe(`${SITE}/recipes`);
  });

  it("stay relative on a single host", () => {
    expect(landingUrl(single)).toBeNull();
    expect(aboutHref(single)).toBe("/about");
    expect(appHref("/recipes", single)).toBe("/recipes");
  });

  it("let the app and its aliases write, never the landing host", () => {
    expect(appOrigins(split)).toEqual([SITE, "https://staging.crispai.yeudaby.com"]);
  });
});

describe("routeByHost", () => {
  const route = (host: string, path: string, search = "") => routeByHost(host, path, search, split);

  it("shows the about page at the landing host's root", () => {
    expect(route("crispai.yeudaby.com", "/")).toEqual({ kind: "rewrite", pathname: "/about" });
    expect(isLandingHost("crispai.yeudaby.com", split)).toBe(true);
  });

  it("sends /about to the landing host's root from any host", () => {
    const landing = { kind: "redirect", url: "https://crispai.yeudaby.com/" };
    expect(route("crispai.yeudaby.com", "/about")).toEqual(landing);
    expect(route("app.crispai.yeudaby.com", "/about")).toEqual(landing);
  });

  it("sends every other landing path to the app, query and all", () => {
    expect(route("crispai.yeudaby.com", "/r/12-cake", "?servings=4")).toEqual({
      kind: "redirect",
      url: `${SITE}/r/12-cake?servings=4`,
    });
  });

  it("serves files on the landing host", () => {
    expect(route("crispai.yeudaby.com", "/manifest.webmanifest")).toEqual({
      kind: "pass",
      noindex: false,
    });
  });

  it("passes the app through and marks aliases noindex", () => {
    expect(route("app.crispai.yeudaby.com", "/")).toEqual({ kind: "pass", noindex: false });
    expect(route("staging.crispai.yeudaby.com", "/r/12-cake")).toEqual({
      kind: "pass",
      noindex: true,
    });
  });

  it("changes nothing on a single host", () => {
    for (const path of ["/", "/about", "/r/12-cake"]) {
      expect(routeByHost("crispai.yeudaby.com", path, "", single)).toEqual({
        kind: "pass",
        noindex: false,
      });
    }
  });
});
