import { createApiClient, unwrap } from "@crispai/api-client";
import type { MetadataRoute } from "next";

import { SERVER_API_URL } from "@/lib/env";
import { searchIndexingEnabled } from "@/lib/seo";
import { PAGE_SIZE, publicRecipes, sitemapEntries } from "@/lib/sitemap";

// Built from the API on request (it is not reachable while the image builds); each API page
// is cached for an hour.
export const dynamic = "force-dynamic";

const REVALIDATE_SECONDS = 3600;

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  if (!searchIndexingEnabled()) return [];
  const api = createApiClient({
    baseUrl: SERVER_API_URL,
    fetch: (input, init) => fetch(input, { ...init, next: { revalidate: REVALIDATE_SECONDS } }),
  });
  try {
    const recipes = await publicRecipes(async (cursor) =>
      unwrap(
        await api.GET("/v1/feed/discover", {
          params: { query: { limit: PAGE_SIZE, ...(cursor ? { cursor } : {}) } },
        }),
      ),
    );
    return sitemapEntries(recipes);
  } catch (error) {
    // The static pages are still worth listing while the API is unreachable.
    console.error("sitemap: could not list recipes", error);
    return sitemapEntries([]);
  }
}
