import type { MetadataRoute } from "next";

import { headers } from "next/headers";

import { loadPublicCatalog } from "@/lib/catalog";
import { isLandingHost, landingUrl } from "@/lib/hosts";
import { searchIndexingEnabled } from "@/lib/seo";
import { sitemapEntries } from "@/lib/sitemap";

// Built from the API on request (it is not reachable while the image builds); each API page
// is cached for an hour.
export const dynamic = "force-dynamic";

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  if (!searchIndexingEnabled()) return [];
  // The landing host (lib/hosts.ts) has one page of its own; the app's pages are on the app host.
  const landing = landingUrl();
  if (landing && isLandingHost((await headers()).get("host"))) return [{ url: landing }];
  try {
    const { recipes, landing } = await loadPublicCatalog();
    return sitemapEntries(
      recipes,
      landing.map((l) => l.path),
    ).filter(dropMovedAbout);
  } catch (error) {
    // The static pages are still worth listing while the API is unreachable.
    console.error("sitemap: could not list recipes", error);
    return sitemapEntries([]).filter(dropMovedAbout);
  }
}

/** With a landing host, /about redirects there, so the app's sitemap leaves it out. */
function dropMovedAbout(entry: { url: string }): boolean {
  return !landingUrl() || new URL(entry.url).pathname !== "/about";
}
