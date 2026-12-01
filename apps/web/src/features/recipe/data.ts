import "server-only";

import { ApiError, createApiClient, type RecipeDocument, unwrap } from "@crispai/api-client";
import { cache } from "react";

import { SERVER_API_URL } from "@/lib/env";
import { accessToken, userApi } from "@/lib/session/server";

const REVALIDATE_SECONDS = 60;

/** Anonymous reads are shared between visitors, so they can be cached. */
function anonymousApi() {
  return createApiClient({
    baseUrl: SERVER_API_URL,
    fetch: (input, init) => fetch(input, { ...init, next: { revalidate: REVALIDATE_SECONDS } }),
  });
}

/**
 * Recipe, or null when it does not exist / is not visible to this viewer. Deduplicated per
 * request. Signed in, the API converts units to the viewer's settings (and shows their own
 * private recipes); anonymous readers see the recipe as written.
 */
export const getRecipe = cache(
  async (id: string, servings?: string | null): Promise<RecipeDocument | null> => {
    const token = await accessToken();
    const load = async (api: ReturnType<typeof anonymousApi>) =>
      unwrap(
        await api.GET("/v1/recipes/{recipe_id}", {
          params: { path: { recipe_id: id }, query: servings ? { servings } : {} },
        }),
      );
    try {
      return await load(token ? userApi(token) : anonymousApi());
    } catch (error) {
      if (error instanceof ApiError && (error.status === 404 || error.status === 422)) return null;
      // A stale session (e.g. a rotated signing key) must not break public pages.
      if (error instanceof ApiError && error.status === 401 && token) {
        return loadAnonymous();
      }
      throw error;
    }

    async function loadAnonymous(): Promise<RecipeDocument | null> {
      try {
        return await load(anonymousApi());
      } catch (error) {
        if (error instanceof ApiError && (error.status === 404 || error.status === 422))
          return null;
        throw error;
      }
    }
  },
);
