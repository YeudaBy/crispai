import { createApiClient, unwrap } from "@crispai/api-client";
import type { MetadataRoute } from "next";

import { SERVER_API_URL } from "@/lib/env";
import { searchIndexingEnabled } from "@/lib/seo";
import { landingQuery } from "@/features/landing/landing";
import { indexableLandingPaths, PAGE_SIZE, publicRecipes, sitemapEntries } from "@/lib/sitemap";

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
    const query = { params: { query: { locale: "he" as const } } };
    const [categories, cuisines, diets] = await Promise.all([
      api.GET("/v1/categories", query).then(unwrap),
      api.GET("/v1/cuisines", query).then(unwrap),
      api.GET("/v1/dietary-flags", query).then(unwrap),
    ]);
    const landing = await indexableLandingPaths(
      [
        ...categories.map((c) => ({ kind: "category" as const, code: c.slug })),
        ...cuisines.map((c) => ({ kind: "cuisine" as const, code: c.slug })),
        ...diets.map((d) => ({ kind: "diet" as const, code: d.code })),
      ],
      async (kind, code, limit) => {
        const page = unwrap(
          await api.GET("/v1/recipes", {
            params: { query: { ...landingQuery(kind, code), limit } as never },
          }),
        );
        return page.items.length;
      },
    );
    return sitemapEntries(recipes, landing);
  } catch (error) {
    // The static pages are still worth listing while the API is unreachable.
    console.error("sitemap: could not list recipes", error);
    return sitemapEntries([]);
  }
}
