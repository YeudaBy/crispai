import type { Schemas } from "@crispai/api-client";
import type { MetadataRoute } from "next";

import { recipePath } from "@/features/recipe/params";
import { absoluteUrl } from "@/lib/seo";

type RecipeSummary = Schemas["RecipeSummary"];

export const PAGE_SIZE = 100;
/** One sitemap file holds up to 50,000 URLs. Split with generateSitemaps before this fills. */
const MAX_RECIPES = 10_000;

const STATIC_PATHS = ["/", "/beta", "/privacy", "/terms"];

/** Every public, published recipe, newest first, as the anonymous discover feed lists them. */
export async function publicRecipes(
  fetchPage: (
    cursor: string | null,
  ) => Promise<{ items: RecipeSummary[]; next_cursor: string | null }>,
): Promise<RecipeSummary[]> {
  const recipes: RecipeSummary[] = [];
  let cursor: string | null = null;
  do {
    const page = await fetchPage(cursor);
    recipes.push(...page.items);
    cursor = page.next_cursor;
  } while (cursor && recipes.length < MAX_RECIPES);
  return recipes.filter((r) => r.visibility === "public" && r.status === "published");
}

/** Recipe pages, then the profiles of the people who wrote them. */
export function sitemapEntries(recipes: RecipeSummary[]): MetadataRoute.Sitemap {
  const entries: MetadataRoute.Sitemap = STATIC_PATHS.map((path) => ({ url: absoluteUrl(path) }));
  const authors = new Map<string, string>();
  for (const recipe of recipes) {
    const modified = recipe.updated_at ?? recipe.published_at;
    entries.push({
      url: absoluteUrl(recipePath(recipe)),
      ...(modified ? { lastModified: modified } : {}),
      ...(recipe.cover?.url ? { images: [absoluteUrl(recipe.cover.url)] } : {}),
    });
    const handle = recipe.author.handle;
    const latest = authors.get(handle);
    if (modified && (!latest || modified > latest)) authors.set(handle, modified);
    else if (!authors.has(handle)) authors.set(handle, "");
  }
  for (const [handle, modified] of authors) {
    entries.push({
      url: absoluteUrl(`/@${handle}`),
      ...(modified ? { lastModified: modified } : {}),
    });
  }
  return entries;
}
