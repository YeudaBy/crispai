import "server-only";

import { createApiClient, unwrap } from "@crispai/api-client";
import { cache } from "react";

import { SERVER_API_URL } from "@/lib/env";

/** Taxonomy changes rarely; share it between visitors for 10 minutes. */
function cachedApi() {
  return createApiClient({
    baseUrl: SERVER_API_URL,
    fetch: (input, init) => fetch(input, { ...init, next: { revalidate: 600 } }),
  });
}

export const getTaxonomy = cache(async () => {
  const api = cachedApi();
  const query = { params: { query: { locale: "he" as const } } };
  const [categories, cuisines, diets] = await Promise.all([
    api.GET("/v1/categories", query).then(unwrap),
    api.GET("/v1/cuisines", query).then(unwrap),
    api.GET("/v1/dietary-flags", query).then(unwrap),
  ]);
  return { categories, cuisines, diets };
});
