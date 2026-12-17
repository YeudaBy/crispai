"use server";

import { unwrap } from "@crispai/api-client";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";

import { type FormState, text } from "@/features/auth/form-state";
import { accessToken, userApi } from "@/lib/session/server";

import { needsStepUp, staffFormState } from "./form-state";

async function decide(call: () => Promise<unknown>, done: string): Promise<FormState> {
  try {
    await call();
  } catch (error) {
    if (needsStepUp(error)) redirect("/staff/verify");
    return staffFormState(error);
  }
  revalidatePath("/staff/verifications");
  return { status: "done", values: { done } };
}

/** Grants the badge, as the kind asked for or the one staff picked. */
export async function approveVerification(
  id: string,
  _previous: FormState,
  form: FormData,
): Promise<FormState> {
  const kind = text(form, "kind");
  const note = text(form, "note");
  const api = userApi(await accessToken());
  return decide(
    async () =>
      unwrap(
        await api.POST("/v1/admin/verifications/{verification_id}/approve", {
          params: { path: { verification_id: id } },
          body: {
            kind: kind === "chef" || kind === "creator" ? kind : null,
            note: note || null,
          },
        }),
      ),
    "verificationApproved",
  );
}

/** Turns a request down. The note goes to the user. */
export async function rejectVerification(
  id: string,
  _previous: FormState,
  form: FormData,
): Promise<FormState> {
  const note = text(form, "note");
  const api = userApi(await accessToken());
  return decide(
    async () =>
      unwrap(
        await api.POST("/v1/admin/verifications/{verification_id}/reject", {
          params: { path: { verification_id: id } },
          body: { note },
        }),
      ),
    "verificationRejected",
  );
}

/** Takes a granted badge away. The note goes to the user. */
export async function revokeVerification(
  userId: string,
  _previous: FormState,
  form: FormData,
): Promise<FormState> {
  const note = text(form, "note");
  const api = userApi(await accessToken());
  return decide(
    async () =>
      unwrap(
        await api.POST("/v1/admin/users/{user_id}/verification/revoke", {
          params: { path: { user_id: userId } },
          body: { note },
        }),
      ),
    "verificationRevoked",
  );
}
