"use server";

import { unwrap } from "@crispai/api-client";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";

import { type FormState, text } from "@/features/auth/form-state";
import { accessToken, userApi } from "@/lib/session/server";

import { needsStepUp, staffFormState } from "./form-state";

/** Sends a team announcement, or a copy to the sender only when "only me" is ticked. */
export async function sendAnnouncement(_previous: FormState, form: FormData): Promise<FormState> {
  const values = { title: text(form, "title"), body: text(form, "body"), url: text(form, "url") };
  const onlyMe = form.has("only_me");
  try {
    unwrap(
      await userApi(await accessToken()).POST("/v1/admin/announcements", {
        body: {
          title: values.title,
          body: values.body,
          url: values.url || null,
          channels: {
            in_app: form.has("channel.in_app"),
            push: form.has("channel.push"),
            email: form.has("channel.email"),
          },
          only_me: onlyMe,
        },
      }),
    );
  } catch (error) {
    if (needsStepUp(error)) redirect("/staff/verify");
    return { ...staffFormState(error), values };
  }
  revalidatePath("/staff/announcements");
  // A test keeps the text, so it can be sent for real next.
  return onlyMe
    ? { status: "done", values: { ...values, done: "tested" } }
    : { status: "done", values: { done: "announced" } };
}
