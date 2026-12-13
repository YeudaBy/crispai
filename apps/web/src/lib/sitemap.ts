import type { Schemas } from "@crispai/api-client";
import type { MetadataRoute } from "next";

import {
  HUB_PATH,
  type LandingKind,
  landingPath,
  MIN_INDEXABLE_RECIPES,
} from "@/features/landing/landing";
import { recipePath } from "@/features/recipe/params";
import { absoluteUrl } from "@/lib/seo";

type RecipeSummary = Schemas["RecipeSummary"];

export const PAGE_SIZE = 100;
/** One sitemap file holds up to 50,000 URLs. Split with generateSitemaps before this fills. */
const MAX_RECIPES = 10_000;

const STATIC_PATHS = ["/", "/about", HUB_PATH, "/beta", "/privacy", "/terms"];

/** Every public, published recipe, newest first, as the anonymous discover feed lists them. */
export async function publicRecipes(
  fetchPage: (
    cursor: string | null,
  ) => Promise<{ items: RecipeSummary[]; next_cursor: string | null }>,
  max = MAX_RECIPES,
): Promise<RecipeSummary[]> {
  const recipes: RecipeSummary[] = [];
  let cursor: string | null = null;
  do {
    const page = await fetchPage(cursor);
    recipes.push(...page.items);
    cursor = page.next_cursor;
  } while (cursor && recipes.length < max);
  return recipes
    .filter((r) => r.visibility === "public" && r.status === "published")
    .slice(0, max);
}

/**
 * Browse pages with enough recipes to be worth a search result. `countUpTo` returns how many
 * public recipes a page lists, stopping at the threshold; a page whose count fails is left out.
 */
export async function indexableLandingPaths(
  items: { kind: LandingKind; code: string }[],
  countUpTo: (kind: LandingKind, code: string, limit: number) => Promise<number>,
): Promise<string[]> {
  const counts = await Promise.all(
    items.map((item) => countUpTo(item.kind, item.code, MIN_INDEXABLE_RECIPES).catch(() => 0)),
  );
  return items.flatMap((item, i) =>
    (counts[i] ?? 0) >= MIN_INDEXABLE_RECIPES ? [landingPath(item.kind, item.code)] : [],
  );
}

/** Static pages, browse pages, recipe pages, then the profiles of the people who wrote them. */
export function sitemapEntries(
  recipes: RecipeSummary[],
  landingPaths: string[] = [],
): MetadataRoute.Sitemap {
  const entries: MetadataRoute.Sitemap = [...STATIC_PATHS, ...landingPaths].map((path) => ({
    url: absoluteUrl(path),
  }));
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
