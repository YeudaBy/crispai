"use server";

import { unwrap } from "@crispai/api-client";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";

import { type FormState, text } from "@/features/auth/form-state";
import { accessToken, userApi } from "@/lib/session/server";

import { needsStepUp, staffFormState } from "./form-state";

async function review(call: () => Promise<unknown>, done: string): Promise<FormState> {
  try {
    await call();
  } catch (error) {
    if (needsStepUp(error)) redirect("/staff/verify");
    return staffFormState(error);
  }
  revalidatePath("/staff/ingredients");
  return { status: "done", values: { done } };
}

/** Adds an author's ingredient to the catalog for everyone, with the names staff fixed. */
export async function approveIngredient(
  id: string,
  _previous: FormState,
  form: FormData,
): Promise<FormState> {
  const nameHe = text(form, "name_he");
  const nameEn = text(form, "name_en");
  const category = text(form, "category");
  const api = userApi(await accessToken());
  return review(
    async () =>
      unwrap(
        await api.POST("/v1/admin/ingredients/{suggestion_id}/approve", {
          params: { path: { suggestion_id: id } },
          body: {
            name_he: nameHe || null,
            name_en: nameEn || null,
            category: category || null,
          },
        }),
      ),
    "approved",
  );
}

/** Turns an author's ingredient down, moving its lines to a catalog ingredient if one is picked. */
export async function rejectIngredient(
  id: string,
  _previous: FormState,
  form: FormData,
): Promise<FormState> {
  const mergeInto = text(form, "merge_into_id");
  const api = userApi(await accessToken());
  return review(
    async () =>
      unwrap(
        await api.POST("/v1/admin/ingredients/{suggestion_id}/reject", {
          params: { path: { suggestion_id: id } },
          body: { merge_into_id: mergeInto || null },
        }),
      ),
    mergeInto ? "merged" : "rejected",
  );
}
