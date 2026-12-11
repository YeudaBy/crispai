import "server-only";

import { createApiClient, unwrap } from "@crispai/api-client";
import { cache } from "react";

import { getTaxonomy } from "@/features/discover/taxonomy";
import { SERVER_API_URL } from "@/lib/env";

import { codeForSlug, LANDING_PAGE_SIZE, type LandingKind, landingQuery } from "./landing";

/** Browse pages show the same list to everyone, so share it for 10 minutes. */
function publicApi() {
  return createApiClient({
    baseUrl: SERVER_API_URL,
    fetch: (input, init) => fetch(input, { ...init, next: { revalidate: 600 } }),
  });
}

export type LandingItem = { code: string; name: string };

/** Every item of one kind, in the order the admin console sets. */
export async function landingItems(kind: LandingKind): Promise<LandingItem[]> {
  const taxonomy = await getTaxonomy();
  if (kind === "diet") return taxonomy.diets.map((d) => ({ code: d.code, name: d.name }));
  const list = kind === "category" ? taxonomy.categories : taxonomy.cuisines;
  return list.map((c) => ({ code: c.slug, name: c.name }));
}

/** The item a URL slug points at, or null (the page then 404s). */
export const findLanding = cache(async (kind: LandingKind, urlSlug: string) => {
  const items = await landingItems(kind);
  const code = codeForSlug(
    urlSlug,
    items.map((i) => i.code),
  );
  return items.find((i) => i.code === code) ?? null;
});

/** First page of public recipes for one browse page. */
export const landingRecipes = cache(async (kind: LandingKind, code: string) => {
  const query = landingQuery(kind, code);
  return unwrap(
    await publicApi().GET("/v1/recipes", {
      params: { query: { ...query, limit: LANDING_PAGE_SIZE } as never },
    }),
  );
});
