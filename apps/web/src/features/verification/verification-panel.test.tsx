import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import type { FormState } from "@/features/auth/form-state";
import { renderWithProviders } from "@/test/render";

import { VerificationPanel } from "./verification-panel";

const checks = (met: boolean) => [
  { check: "email_verified", met: true, required: null, current: null },
  { check: "profile_complete", met, required: null, current: null },
  { check: "min_recipes", met, required: 5, current: met ? 7 : 2 },
  { check: "account_age", met: true, required: 30, current: 90 },
];

const request = {
  id: "v-1",
  kind: "chef",
  status: "pending",
  links: ["https://www.instagram.com/dana/"],
  statement: null,
  proof_code: "crispi-AB3CD",
  review_note: null,
  decided_at: null,
  created_at: "2026-12-16T08:00:00Z",
};

function actions() {
  return {
    request: vi.fn<(previous: FormState, form: FormData) => Promise<FormState>>(async () => ({
      status: "done",
      values: { done: "requested" },
    })),
    withdraw: vi.fn<(previous: FormState) => Promise<FormState>>(async () => ({
      status: "done",
      values: { done: "withdrawn" },
    })),
  };
}

describe("VerificationPanel", () => {
  it("lists what is missing and hides the form until every check is met", () => {
    renderWithProviders(
      <VerificationPanel
        mine={{ kind: null, eligible: false, checks: checks(false), request: null } as never}
        actions={actions()}
      />,
    );
    expect(screen.getByText(/לפחות 5 מתכונים שפרסמתם \(עכשיו 2\)/)).toBeInTheDocument();
    expect(screen.getAllByText("עוד לא")).toHaveLength(2);
    expect(screen.getByRole("link", { name: "לעריכת הפרופיל" })).toHaveAttribute(
      "href",
      "/settings/profile",
    );
    expect(screen.queryByRole("button", { name: "שליחת הבקשה" })).not.toBeInTheDocument();
  });

  it("sends the kind and links when the account can ask", async () => {
    const user = userEvent.setup();
    const a = actions();
    renderWithProviders(
      <VerificationPanel
        mine={{ kind: null, eligible: true, checks: checks(true), request: null } as never}
        actions={a}
      />,
    );
    await user.click(screen.getByRole("radio", { name: /שף או שפית/ }));
    await user.type(screen.getByLabelText("קישורים לחשבונות שלכם"), "instagram.com/dana");
    await user.click(screen.getByRole("button", { name: "שליחת הבקשה" }));
    const form = a.request.mock.calls[0]?.[1];
    expect(form?.get("kind")).toBe("chef");
    expect(form?.get("links")).toBe("instagram.com/dana");
  });

  it("shows the proof code while the request waits, and can withdraw it", async () => {
    const user = userEvent.setup();
    const a = actions();
    renderWithProviders(
      <VerificationPanel
        mine={{ kind: null, eligible: true, checks: checks(true), request } as never}
        actions={a}
      />,
    );
    expect(screen.getByText("crispi-AB3CD")).toBeInTheDocument();
    await user.click(screen.getByRole("button", { name: "ביטול הבקשה" }));
    expect(a.withdraw).toHaveBeenCalled();
  });

  it("shows staff's note after a rejection", () => {
    renderWithProviders(
      <VerificationPanel
        mine={
          {
            kind: null,
            eligible: true,
            checks: checks(true),
            request: { ...request, status: "rejected", review_note: "הקוד לא בביו" },
          } as never
        }
        actions={actions()}
      />,
    );
    expect(screen.getByText("הבקשה הקודמת לא אושרה")).toBeInTheDocument();
    expect(screen.getByText("מה הצוות כתב: הקוד לא בביו")).toBeInTheDocument();
  });

  it("names the badge the account has", () => {
    renderWithProviders(
      <VerificationPanel
        mine={{ kind: "chef", eligible: true, checks: checks(true), request: null } as never}
        actions={actions()}
      />,
    );
    expect(screen.getByRole("img", { name: "שף/ית מאומת/ת" })).toBeInTheDocument();
  });
});
