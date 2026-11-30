"use client";

import { type MeasurementSystem, type RecipeDocument, unwrap } from "@crispai/api-client";
import { keepPreviousData, useQuery } from "@tanstack/react-query";

import { browserApi } from "@/lib/api/browser";

/** The recipe at a given servings count / unit system. Conversion happens on the API. */
export function useScaledRecipe(
  initial: RecipeDocument,
  servings: number,
  system: MeasurementSystem | null,
) {
  const base = Number(initial.servings.amount);
  const changed = servings !== base || system !== null;
  const query = useQuery({
    queryKey: ["recipe", initial.id, initial.version, servings, system],
    enabled: changed,
    placeholderData: keepPreviousData,
    queryFn: async ({ signal }) =>
      unwrap(
        await browserApi.GET("/v1/recipes/{recipe_id}", {
          params: {
            path: { recipe_id: initial.id },
            query: { servings, ...(system ? { system } : {}) },
          },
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
