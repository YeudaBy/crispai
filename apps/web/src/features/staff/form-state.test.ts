import { ApiError } from "@crispai/api-client";
import { describe, expect, it } from "vitest";

import { needsStepUp, staffFormState } from "./form-state";

function problem(status: number, code: string, errors?: { loc: string[]; code: string }[]) {
  return new ApiError(status, {
    type: "about:blank",
    title: code,
    status,
    code,
    ...(errors ? { errors: errors.map((e) => ({ ...e, msg: "" })) } : {}),
  } as never);
}

describe("staffFormState", () => {
  it("puts a wrong code and an empty note next to their fields", () => {
    expect(
      staffFormState(
        problem(422, "validation_error", [{ loc: ["body", "code"], code: "mfa_code_invalid" }]),
      ),
    ).toEqual({ status: "error", fields: { code: "mfa_code_invalid" } });
    expect(
      staffFormState(
        problem(422, "validation_error", [{ loc: ["body", "note"], code: "missing" }]),
      ),
    ).toEqual({ status: "error", fields: { note: "note_required" } });
  });

  it("knows the moderation conflicts and falls back to a generic message", () => {
    expect(staffFormState(problem(409, "report_closed")).error).toBe("report_closed");
    expect(staffFormState(problem(429, "too_many_requests")).error).toBe("rate_limited");
    expect(staffFormState(problem(500, "boom")).error).toBe("generic");
    expect(staffFormState(new Error("offline")).error).toBe("generic");
  });

  it("spots a lapsed second step", () => {
    expect(needsStepUp(problem(403, "mfa_required"))).toBe(true);
    expect(needsStepUp(problem(403, "forbidden"))).toBe(false);
  });
});
