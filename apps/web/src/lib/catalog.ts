import { createApiClient, unwrap, type Schemas } from "@crispai/api-client";

import { landingPath, landingQuery, type LandingKind } from "@/features/landing/landing";
import { SERVER_API_URL } from "@/lib/env";
import { indexableLandingPaths, PAGE_SIZE, publicRecipes } from "@/lib/sitemap";

/** API pages are cached this long; crawlers don't need fresher lists. */
const REVALIDATE_SECONDS = 3600;

export type LandingLink = { kind: LandingKind; name: string; path: string };

export type PublicCatalog = {
  recipes: Schemas["RecipeSummary"][];
  /** Browse pages with enough public recipes to be worth listing. */
  landing: LandingLink[];
};

/**
 * What the site shows to anyone signed out: public recipes (newest first) and the browse
 * pages worth a search result. Shared by /sitemap.xml and /llms.txt, read from the API on
 * request because it can't be reached while the image builds.
 */
export async function loadPublicCatalog(maxRecipes?: number): Promise<PublicCatalog> {
  const api = createApiClient({
    baseUrl: SERVER_API_URL,
    fetch: (input, init) => fetch(input, { ...init, next: { revalidate: REVALIDATE_SECONDS } }),
  });
  const recipes = await publicRecipes(
    async (cursor) =>
      unwrap(
        await api.GET("/v1/feed/discover", {
          params: { query: { limit: PAGE_SIZE, ...(cursor ? { cursor } : {}) } },
        }),
      ),
    maxRecipes,
  );
  const query = { params: { query: { locale: "he" as const } } };
  const [categories, cuisines, diets] = await Promise.all([
    api.GET("/v1/categories", query).then(unwrap),
    api.GET("/v1/cuisines", query).then(unwrap),
    api.GET("/v1/dietary-flags", query).then(unwrap),
  ]);
  const items = [
    ...categories.map((c) => ({ kind: "category" as const, code: c.slug, name: c.name })),
    ...cuisines.map((c) => ({ kind: "cuisine" as const, code: c.slug, name: c.name })),
    ...diets.map((d) => ({ kind: "diet" as const, code: d.code, name: d.name })),
  ];
  const paths = new Set(
    await indexableLandingPaths(items, async (kind, code, limit) => {
      const page = unwrap(
        await api.GET("/v1/recipes", {
          params: { query: { ...landingQuery(kind, code), limit } as never },
        }),
      );
      return page.items.length;
    }),
  );
  const landing = items.flatMap((item) => {
    const path = landingPath(item.kind, item.code);
    return paths.has(path) ? [{ kind: item.kind, name: item.name, path }] : [];
  });
  return { recipes, landing };
}
