import { ApiError } from "@crispai/api-client";

import type { FormState } from "@/features/auth/form-state";

/** API error codes with their own message under `staff.errors`. */
const KNOWN = new Set([
  "mfa_code_invalid",
  "mfa_setup_not_started",
  "mfa_already_enrolled",
  "mfa_staff_only",
  "report_closed",
  "content_gone",
  "cannot_hide_user",
  "rate_limited",
  "no_channels",
  "already_reviewed",
  "unknown_category",
  "unknown_ingredient",
  "verification_already_decided",
  "verification_none",
]);

/**
 * Turn a failed staff call into form state. Errors are message keys under `staff.errors`.
 * A wrong code comes back as a validation error on `code`; an empty note as one on `note`
 * or `reason`.
 */
export function staffFormState(error: unknown): FormState {
  const base: FormState = { status: "error", error: "generic" };
  if (!(error instanceof ApiError)) return base;
  if (error.code === "validation_error" && error.problem?.errors?.length) {
    const fields: Record<string, string> = {};
    for (const item of error.problem.errors) {
      const field = String(item.loc.at(-1) ?? "");
      if (!field || fields[field]) continue;
      if (KNOWN.has(item.code)) fields[field] = item.code;
      else if (field === "note" || field === "reason") fields[field] = "note_required";
      else if (field === "code") fields[field] = "mfa_code_invalid";
      else if (field === "url") fields[field] = "url_invalid";
      else fields[field] = "generic";
    }
    return { status: "error", fields };
  }
  if (KNOWN.has(error.code)) return { ...base, error: error.code };
  if (error.status === 429) return { ...base, error: "rate_limited" };
  return base;
}

/** True when the API wants a fresh authenticator code before staff routes. */
export function needsStepUp(error: unknown): boolean {
  return error instanceof ApiError && error.code === "mfa_required";
}
