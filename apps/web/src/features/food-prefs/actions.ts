"use server";

import { unwrap } from "@crispai/api-client";
import { redirect } from "next/navigation";

import type { FormState } from "@/features/auth/form-state";
import { accessToken, userApi } from "@/lib/session/server";
import { safeNextPath } from "@/lib/session/origin";

import { preferencesFromForm } from "./model";

/** Settings: save and stay. */
export async function saveFoodPrefs(_previous: FormState, form: FormData): Promise<FormState> {
  try {
    const api = userApi(await accessToken());
    unwrap(await api.PUT("/v1/me/food-preferences", { body: preferencesFromForm(form) }));
  } catch {
    return { status: "error", error: "generic" };
  }
  return { status: "done" };
}

/** Sign-up step: save, then on to the next step. */
export async function saveFoodPrefsAndContinue(
  _previous: FormState,
  form: FormData,
): Promise<FormState> {
  const result = await saveFoodPrefs(_previous, form);
  if (result.status === "error") return result;
  redirect(safeNextPath(form.get("next")));
}

/** Skip (sign-up step) or "not now" (home card): remember we asked, change nothing else. */
export async function skipFoodPrefs(_previous: FormState, form: FormData): Promise<FormState> {
  try {
    unwrap(await userApi(await accessToken()).POST("/v1/me/food-preferences/asked"));
  } catch {
    return { status: "error", error: "generic" };
  }
  const next = form.get("next");
  if (next) redirect(safeNextPath(next));
  return { status: "done" };
}
