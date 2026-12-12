"use server";

import { unwrap } from "@crispai/api-client";
import { redirect } from "next/navigation";

import { type FormState, text } from "@/features/auth/form-state";
import { welcomeSettingsFromForm } from "@/features/settings/notification-settings";
import { accessToken, userApi } from "@/lib/session/server";
import { safeNextPath } from "@/lib/session/origin";

const VISIBILITY = new Set(["public", "followers", "anonymous"] as const);
type Visibility = "public" | "followers" | "anonymous";

/** The welcome step after sign-up: what to hear about, and who sees your activity. */
export async function saveWelcome(_previous: FormState, form: FormData): Promise<FormState> {
  const visibility = text(form, "activity_visibility");
  try {
    const api = userApi(await accessToken());
    unwrap(await api.PUT("/v1/notifications/settings", { body: welcomeSettingsFromForm(form) }));
    if (VISIBILITY.has(visibility as Visibility)) {
      unwrap(
        await api.PATCH("/v1/me", {
          body: { activity_visibility: visibility as Visibility },
        }),
      );
    }
  } catch {
    return { status: "error", error: "generic" };
  }
  redirect(safeNextPath(form.get("next")));
}
