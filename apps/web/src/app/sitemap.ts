import type { MetadataRoute } from "next";

import { loadPublicCatalog } from "@/lib/catalog";
import { searchIndexingEnabled } from "@/lib/seo";
import { sitemapEntries } from "@/lib/sitemap";

// Built from the API on request (it is not reachable while the image builds); each API page
// is cached for an hour.
export const dynamic = "force-dynamic";

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  if (!searchIndexingEnabled()) return [];
  try {
    const { recipes, landing } = await loadPublicCatalog();
    return sitemapEntries(
      recipes,
      landing.map((l) => l.path),
    );
  } catch (error) {
    // The static pages are still worth listing while the API is unreachable.
    console.error("sitemap: could not list recipes", error);
    return sitemapEntries([]);
  }
}
