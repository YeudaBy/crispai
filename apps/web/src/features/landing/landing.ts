import type { Schemas } from "@crispai/api-client";

import { websiteId } from "@/features/recipe/jsonld";
import { recipePath } from "@/features/recipe/params";
import { absoluteUrl } from "@/lib/seo";

type RecipeSummary = Schemas["RecipeSummary"];
type Json = Record<string, unknown>;

/**
 * Browse pages people can land on from a search ("מתכונים למאפים", "מתכונים טבעוניים").
 * Each lists the public recipes of one category, cuisine or dietary flag.
 */
export type LandingKind = "category" | "cuisine" | "diet";

/** Below this many recipes a page is too thin for search engines: noindex, not in the sitemap. */
export const MIN_INDEXABLE_RECIPES = 3;

/** First page of recipes shown on a browse page; the rest load with "load more". */
export const LANDING_PAGE_SIZE = 24;

export const HUB_PATH = "/recipes";

const BASE: Record<LandingKind, string> = {
  category: "/recipes",
  cuisine: "/cuisines",
  diet: "/diets",
};

/** URLs use hyphens (Google's advice); taxonomy codes use underscores. */
export function toUrlSlug(code: string): string {
  return code.replaceAll("_", "-");
}

export function landingPath(kind: LandingKind, code: string): string {
  return `${BASE[kind]}/${encodeURIComponent(toUrlSlug(code))}`;
}

/** The taxonomy code a URL slug stands for, or null when no item matches. */
export function codeForSlug(urlSlug: string, codes: readonly string[]): string | null {
  const wanted = decodeURIComponent(urlSlug).toLowerCase();
  return codes.find((code) => toUrlSlug(code).toLowerCase() === wanted) ?? null;
}

/** Search API filters for one browse page. */
export function landingQuery(kind: LandingKind, code: string): Record<string, string | string[]> {
  const filter = kind === "diet" ? { diet: [code] } : { [kind]: code };
  return { ...filter, sort: "popular" };
}

/** CollectionPage with the listed recipes, plus Home > Recipes > this page. */
export function landingJsonLd(args: {
  name: string;
  description: string;
  path: string;
  recipes: RecipeSummary[];
  homeName: string;
  hubName: string;
}): Json[] {
  const url = absoluteUrl(args.path);
  const crumbs = [
    { name: args.homeName, item: absoluteUrl("/") },
    { name: args.hubName, item: absoluteUrl(HUB_PATH) },
    ...(args.path === HUB_PATH ? [] : [{ name: args.name, item: url }]),
  ];
  return [
    {
      "@context": "https://schema.org",
      "@type": "CollectionPage",
      "@id": `${url}#page`,
      url,
      name: args.name,
      description: args.description,
      inLanguage: "he",
      isPartOf: { "@id": websiteId() },
      ...(args.recipes.length
        ? {
            mainEntity: {
              "@type": "ItemList",
              itemListElement: args.recipes.map((recipe, i) => ({
                "@type": "ListItem",
                position: i + 1,
                url: absoluteUrl(recipePath(recipe)),
              })),
            },
          }
        : {}),
    },
    {
      "@context": "https://schema.org",
      "@type": "BreadcrumbList",
      itemListElement: crumbs.map((crumb, i) => ({
        "@type": "ListItem",
        position: i + 1,
        ...crumb,
      })),
    },
  ];
}
