"use server";

import { type Schemas, unwrap } from "@crispai/api-client";
import { revalidatePath } from "next/cache";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";

import { type FormState, text } from "@/features/auth/form-state";
import { forwardingApi } from "@/lib/api/forwarded";
import { writeSession } from "@/lib/session/cookies";
import { accessToken, userApi } from "@/lib/session/server";

import { needsStepUp, staffFormState } from "./form-state";

/** What the setup screen needs: the key to type into the app, and a link that adds it. */
export type SetupState =
  | { status: "idle" }
  | { status: "ready"; secret: string; uri: string }
  | { status: "error"; error: string };

/**
 * Starts (or restarts) enrolment. The key is shown once, to the person setting it up; the
 * API keeps only an encrypted copy until the first code confirms it.
 */
export async function startTotpSetup(): Promise<SetupState> {
  try {
    const setup = unwrap(await userApi(await accessToken()).POST("/v1/auth/mfa/totp/setup"));
    return { status: "ready", secret: setup.secret, uri: setup.otpauth_uri };
  } catch (error) {
    return { status: "error", error: staffFormState(error).error ?? "generic" };
  }
}

async function finishStep(
  path: "/v1/auth/mfa/totp/confirm" | "/v1/auth/mfa/verify",
  form: FormData,
): Promise<FormState> {
  const code = text(form, "code").replace(/\s+/g, "");
  let result: Schemas["AuthResult"];
  try {
    result = unwrap(await (await forwardingApi()).POST(path, { body: { code } }));
  } catch (error) {
    return staffFormState(error);
  }
  // The API swapped the session for one that carries the second step.
  writeSession(await cookies(), result);
  redirect("/staff");
}

export async function confirmTotp(_previous: FormState, form: FormData): Promise<FormState> {
  return finishStep("/v1/auth/mfa/totp/confirm", form);
}

export async function verifyStaffCode(_previous: FormState, form: FormData): Promise<FormState> {
  return finishStep("/v1/auth/mfa/verify", form);
}

/** Runs a moderation call, sending the person back to the code screen if the step-up lapsed. */
async function moderate(call: () => Promise<unknown>, done: string): Promise<FormState> {
  try {
    await call();
  } catch (error) {
    if (needsStepUp(error)) redirect("/staff/verify");
    return staffFormState(error);
  }
  revalidatePath("/staff");
  return { status: "done", values: { done } };
}

export async function claimReport(reportId: string): Promise<FormState> {
  const api = userApi(await accessToken());
  return moderate(
    async () =>
      unwrap(
        await api.POST("/v1/admin/reports/{report_id}/claim", {
          params: { path: { report_id: reportId } },
        }),
      ),
    "claimed",
  );
}

const DECISIONS = new Set(["hide", "keep", "dismiss"]);

/** One form, three buttons: hide the content, close the report as is, or dismiss it. */
export async function decideReport(
  reportId: string,
  _previous: FormState,
  form: FormData,
): Promise<FormState> {
  const decision = text(form, "decision");
  if (!DECISIONS.has(decision)) return { status: "error", error: "generic" };
  const note = text(form, "note");
  const api = userApi(await accessToken());
  const path = { params: { path: { report_id: reportId } } };
  if (decision === "dismiss") {
    return moderate(
      async () =>
        unwrap(
          await api.POST("/v1/admin/reports/{report_id}/dismiss", {
            ...path,
            body: note ? { note } : {},
          }),
        ),
      "dismissed",
    );
  }
  return moderate(
    async () =>
      unwrap(
        await api.POST("/v1/admin/reports/{report_id}/resolve", {
          ...path,
          body: { action: decision === "hide" ? "hide" : "none", note },
        }),
      ),
    decision === "hide" ? "hidden" : "kept",
  );
}

const TARGETS = new Set<Schemas["ReportTarget"]>(["recipe", "comment", "user", "cooked_post"]);

/** Shows hidden content again. The reason goes into the audit log. */
export async function restoreContent(
  target: { type: Schemas["ReportTarget"]; id: string },
  _previous: FormState,
  form: FormData,
): Promise<FormState> {
  if (!TARGETS.has(target.type)) return { status: "error", error: "generic" };
  const api = userApi(await accessToken());
  return moderate(
    async () =>
      unwrap(
        await api.POST("/v1/admin/moderation/restore", {
          body: { target_type: target.type, target_id: target.id, reason: text(form, "reason") },
        }),
      ),
    "restored",
  );
}
