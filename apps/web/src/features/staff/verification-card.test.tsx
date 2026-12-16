import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import type { FormState } from "@/features/auth/form-state";
import { renderWithProviders } from "@/test/render";

import { VerificationReviewCard } from "./verification-card";

const user = {
  id: "u-1",
  handle: "dana",
  display_name: "Dana Levi",
  avatar_url: null,
  default_avatar: "carrot",
  is_verified_creator: false,
  verification_kind: null,
};

const item = {
  id: "v-1",
  kind: "creator",
  status: "pending",
  links: ["https://www.tiktok.com/@dana"],
  statement: "אני מצלמת מתכונים כל שבוע",
  proof_code: "crispi-AB3CD",
  review_note: null,
  decided_at: null,
  created_at: "2026-12-16T08:00:00Z",
  user,
  reviewer: null,
  account_created_at: "2026-06-01T08:00:00Z",
  recipe_count: 12,
  follower_count: 340,
  mfa_enabled: false,
};

function setup(overrides: Record<string, unknown> = {}) {
  const done = (key: string) =>
    vi.fn<(previous: FormState, form: FormData) => Promise<FormState>>(async () => ({
      status: "done",
      values: { done: key },
    }));
  const actions = {
    approve: done("verificationApproved"),
    reject: done("verificationRejected"),
    revoke: done("verificationRevoked"),
  };
  renderWithProviders(
    <VerificationReviewCard item={{ ...item, ...overrides } as never} actions={actions} />,
  );
  return actions;
}

describe("VerificationReviewCard", () => {
  it("shows the code to look for and opens links in a new tab", () => {
    setup();
    expect(screen.getByText("crispi-AB3CD")).toBeInTheDocument();
    const link = screen.getByRole("link", { name: "https://www.tiktok.com/@dana" });
    expect(link).toHaveAttribute("target", "_blank");
    expect(link).toHaveAttribute("rel", expect.stringContaining("noopener"));
    expect(screen.getByText(/12 מתכונים/)).toBeInTheDocument();
  });

  it("approves with the kind staff picked", async () => {
    const u = userEvent.setup();
    const actions = setup();
    await u.selectOptions(screen.getByLabelText("לאשר בתור"), "chef");
    await u.click(screen.getByRole("button", { name: "לאשר" }));
    expect(actions.approve.mock.calls[0]?.[1].get("kind")).toBe("chef");
  });

  it("rejects with a note", async () => {
    const u = userEvent.setup();
    const actions = setup();
    await u.type(screen.getByLabelText("למה? המשתמש/ת יראו את זה"), "הקוד לא בביו");
    await u.click(screen.getByRole("button", { name: "לא לאשר" }));
    expect(actions.reject.mock.calls[0]?.[1].get("note")).toBe("הקוד לא בביו");
  });

  it("offers to take back a badge that is still on the account", () => {
    setup({
      status: "approved",
      user: { ...user, is_verified_creator: true, verification_kind: "creator" },
      reviewer: { ...user, id: "u-2", display_name: "Mod" },
      decided_at: "2026-12-16T09:00:00Z",
    });
    expect(screen.queryByRole("button", { name: "לאשר" })).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "להסיר את התג" })).toBeInTheDocument();
  });
});
