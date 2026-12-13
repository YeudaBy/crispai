import type { MetadataRoute } from "next";

import { headers } from "next/headers";

import { hostLayout, isLandingHost, landingUrl, normalizeHost } from "@/lib/hosts";
import { absoluteUrl, searchIndexingEnabled, TRAINING_CRAWLERS } from "@/lib/seo";

// SEARCH_INDEXING is read when the request comes in, so one image serves every environment.
export const dynamic = "force-dynamic";

/** Signed-in screens and endpoints with nothing for search; their pages say noindex too. */
const PRIVATE_PATHS = [
  "/api/",
  "/v1/",
  "/r/*/edit",
  "/r/*/cook",
  "/new",
  "/settings",
  "/saved",
  "/shopping",
  "/pantry",
  "/kitchen",
  "/notifications",
  "/staff",
];

export default async function robots(): Promise<MetadataRoute.Robots> {
  const host = (await headers()).get("host");
  // An alias (SITE_ALIASES, such as staging) is a copy of the app: keep it out of search.
  const alias = hostLayout().aliasHosts.includes(normalizeHost(host) ?? "");
  if (!searchIndexingEnabled() || alias) {
    return { rules: [{ userAgent: "*", disallow: "/" }] };
  }
  // The landing host (lib/hosts.ts) is one public page with its own sitemap.
  const landing = landingUrl();
  if (landing && isLandingHost(host)) {
    return {
      rules: [
        { userAgent: "*", allow: "/" },
        { userAgent: [...TRAINING_CRAWLERS], disallow: "/" },
      ],
      sitemap: new URL("/sitemap.xml", landing).toString(),
    };
  }
  return {
    rules: [
      { userAgent: "*", allow: "/", disallow: PRIVATE_PATHS },
      { userAgent: [...TRAINING_CRAWLERS], disallow: "/" },
    ],
    sitemap: absoluteUrl("/sitemap.xml"),
  };
}
