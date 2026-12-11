import { ApiError } from "@crispai/api-client";

/**
 * What a Server Action hands back to its form. Errors are message keys (`auth.errors.*`),
 * translated on the client, so actions never deal with UI text.
 */
export interface FormState {
  status: "idle" | "error" | "done";
  error?: string;
  fields?: Partial<Record<string, string>>;
  values?: Partial<Record<string, string>>;
}

export const IDLE: FormState = { status: "idle" };

const KNOWN = new Set([
  "invalid_credentials",
  "account_suspended",
  "email_taken",
  "handle_taken",
  "password_breached",
  "invalid_token",
  "invalid_password",
  "rate_limited",
  "oauth_invalid",
  "oauth_email_required",
]);

/** Field-level message key for one API validation error. */
function fieldKey(code: string, field: string): string {
  if (KNOWN.has(code)) return code; // e.g. password_breached arrives as a field error
  if (code === "missing") return "required";
  if (field === "email") return "invalid_email";
  if (field === "handle") return "invalid_handle";
  if (code === "string_too_short" && field.includes("password")) return "too_short";
  if (code === "string_too_short") return "required";
  return "generic";
}

/** Turn any failure into form state. Unknown errors become a generic message. */
export function toFormState(error: unknown, values?: FormState["values"]): FormState {
  const base: FormState = { status: "error", error: "generic", ...(values ? { values } : {}) };
  if (!(error instanceof ApiError)) return base;
  if (error.code === "validation_error" && error.problem?.errors?.length) {
    const fields: Record<string, string> = {};
    for (const item of error.problem.errors) {
      const field = String(item.loc.at(-1) ?? "");
      if (field && !fields[field]) fields[field] = fieldKey(item.code, field);
    }
    return { status: "error", fields, ...(values ? { values } : {}) };
  }
  if (KNOWN.has(error.code)) return { ...base, error: error.code };
  if (error.status === 429) return { ...base, error: "rate_limited" };
  return base;
}

export function text(form: FormData, name: string): string {
  const value = form.get(name);
  return typeof value === "string" ? value.trim() : "";
}

/** Passwords are taken exactly as typed: no trimming. */
export function secret(form: FormData, name: string): string {
  const value = form.get(name);
  return typeof value === "string" ? value : "";
}
