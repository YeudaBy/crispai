import "server-only";

import type { Schemas } from "@crispai/api-client";

import { serverApi } from "@/lib/api/server";
import { accessToken, userApi } from "@/lib/session/server";

import type { FoodPreferences } from "./model";

/** The allergens people can mark, in the order the API lists them. */
export async function getAllergens(): Promise<Schemas["AllergenInfo"][]> {
  const { data } = await (
    await serverApi()
  )
    .GET("/v1/allergens")
    .catch(() => ({ data: undefined }));
  return data ?? [];
}

/** The signed-in person's food preferences, or null if they can't be read. */
export async function getFoodPrefs(): Promise<FoodPreferences | null> {
  const { data } = await userApi(await accessToken())
    .GET("/v1/me/food-preferences")
    .catch(() => ({ data: undefined }));
  return data ?? null;
}
