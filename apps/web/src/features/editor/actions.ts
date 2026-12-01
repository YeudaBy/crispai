"use server";

import { unwrap } from "@crispai/api-client";
import { redirect } from "next/navigation";

import { type FormState, text, toFormState } from "@/features/auth/form-state";
import { accessToken, userApi } from "@/lib/session/server";

/** Create a private draft with just a title and language, then open the editor. */
export async function createDraft(_previous: FormState, form: FormData): Promise<FormState> {
  const title = text(form, "title").slice(0, 120);
  const language = text(form, "language") === "en" ? "en" : "he";
  let id: string;
  try {
    const created = unwrap(
      await userApi(await accessToken()).POST("/v1/recipes", {
        body: {
          title,
          language,
          visibility: "public",
          gallery_media_ids: [],
          servings: { amount: 4, unit: "servings" },
          times: {},
          category_ids: [],
          tags: [],
          dietary_flags: [],
          ingredient_sections: [],
          step_sections: [],
          equipment: [],
          links: [],
          source: { type: "original" },
        },
      }),
    );
    id = created.id;
  } catch (error) {
    return toFormState(error, { title });
  }
  redirect(`/r/${id}/edit`);
}
