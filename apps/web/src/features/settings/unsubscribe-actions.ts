"use server";

import { type FormState, text } from "@/features/auth/form-state";
import { userApi } from "@/lib/session/server";

/** The button on /unsubscribe. Needs no sign-in: the token from the email is the proof. */
export async function unsubscribe(_previous: FormState, form: FormData): Promise<FormState> {
  const token = text(form, "token");
  const what = text(form, "what") === "announcements" ? "announcements" : "notifications";
  try {
    const { response } = await userApi(undefined).POST("/v1/notifications/unsubscribe", {
      body: { token, what },
    });
    return response.ok ? { status: "done" } : { status: "error", error: "generic" };
  } catch {
    return { status: "error", error: "generic" };
  }
}
