"use client";

import { type RecipeDocument, unwrap } from "@crispai/api-client";
import { keepPreviousData, useQuery } from "@tanstack/react-query";

import { browserApi } from "@/lib/api/browser";

/**
 * The recipe at a given servings count. Scaling (and unit conversion to the viewer's
 * settings) happens on the API, the single source of truth for quantities.
 */
export function useScaledRecipe(initial: RecipeDocument, servings: number) {
  const changed = servings !== Number(initial.servings.amount);
  const query = useQuery({
    queryKey: ["recipe", initial.id, initial.version, servings],
    enabled: changed,
    placeholderData: keepPreviousData,
    queryFn: async ({ signal }) =>
      unwrap(
        await browserApi.GET("/v1/recipes/{recipe_id}", {
          params: { path: { recipe_id: initial.id }, query: { servings } },
          signal,
        }),
      ),
  });
  return {
    recipe: changed ? (query.data ?? initial) : initial,
    loading: changed && query.isFetching,
    error: changed && query.isError,
  };
}
