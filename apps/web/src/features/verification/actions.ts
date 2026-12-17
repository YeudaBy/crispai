"use server";

import { ApiError, unwrap } from "@crispai/api-client";
import { revalidatePath } from "next/cache";

import { type FormState, text } from "@/features/auth/form-state";
import { accessToken, userApi } from "@/lib/session/server";

import { parseLinks } from "./links";

const KINDS = new Set(["chef", "creator"]);
const KNOWN = new Set([
  "verification_pending",
  "verification_not_eligible",
  "verification_already_granted",
]);

function failed(error: unknown, values?: FormState["values"]): FormState {
  const kept = values ? { values } : {};
  const base: FormState = { status: "error", error: "generic", ...kept };
  if (!(error instanceof ApiError)) return base;
  if (error.code === "validation_error" && error.problem?.errors?.length) {
    const links = error.problem.errors.some((item) => item.loc.includes("links"));
    if (links) return { status: "error", fields: { links: "links_invalid" }, ...kept };
    return base;
  }
  if (KNOWN.has(error.code)) return { ...base, error: error.code };
  return base;
}

/** Asks for a verified badge with the links and note from the form. */
export async function requestVerification(
  _previous: FormState,
  form: FormData,
): Promise<FormState> {
  const kind = text(form, "kind");
  const rawLinks = text(form, "links");
  const statement = text(form, "statement");
  const values = { kind, links: rawLinks, statement };
  if (!KINDS.has(kind)) return { status: "error", error: "generic", values };
  const links = parseLinks(rawLinks);
  if (links.length === 0) return { status: "error", fields: { links: "links_required" }, values };
  if (links.length > 5) return { status: "error", fields: { links: "links_too_many" }, values };
  try {
    unwrap(
      await userApi(await accessToken()).POST("/v1/me/verification", {
        body: { kind: kind as "chef" | "creator", links, statement: statement || null },
      }),
    );
  } catch (error) {
    return failed(error, values);
  }
  revalidatePath("/settings/verification");
  return { status: "done", values: { done: "requested" } };
}

/** Withdraws the request that is waiting. */
export async function withdrawVerification(): Promise<FormState> {
  try {
    unwrap(await userApi(await accessToken()).DELETE("/v1/me/verification"));
  } catch (error) {
    return failed(error);
  }
  revalidatePath("/settings/verification");
  return { status: "done", values: { done: "withdrawn" } };
}
