import "server-only";

import { ApiError, createApiClient, type RecipeDocument, unwrap } from "@crispai/api-client";
import { cache } from "react";

import { SERVER_API_URL } from "@/lib/env";

const REVALIDATE_SECONDS = 60;

function api(locale: string) {
  return createApiClient({
    baseUrl: SERVER_API_URL,
    headers: { "Accept-Language": locale },
    fetch: (input, init) => fetch(input, { ...init, next: { revalidate: REVALIDATE_SECONDS } }),
  });
}

/** Public recipe, or null when it does not exist / is not visible. Deduplicated per request. */
export const getRecipe = cache(
  async (
    locale: string,
    id: string,
    servings?: string | null,
    system?: "metric" | "imperial" | null,
  ): Promise<RecipeDocument | null> => {
    try {
      return unwrap(
        await api(locale).GET("/v1/recipes/{recipe_id}", {
          params: {
            path: { recipe_id: id },
            query: {
              ...(servings ? { servings } : {}),
              ...(system ? { system } : {}),
            },
          },
        }),
      );
    } catch (error) {
      if (error instanceof ApiError && (error.status === 404 || error.status === 422)) return null;
      throw error;
    }
  },
);
