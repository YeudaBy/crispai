import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import type { FormState } from "@/features/auth/form-state";
import { renderWithProviders } from "@/test/render";

import type { SetupState } from "./actions";
import { groupKey, SetupForm } from "./setup-form";

const URI = "otpauth://totp/Crispi:staff%40example.com?secret=ABCD&issuer=Crispi";

describe("SetupForm", () => {
  it("shows the key in groups, a link for the app, then takes the first code", async () => {
    const start = vi.fn(async (): Promise<SetupState> => ({
      status: "ready",
      secret: "ABCDEFGHIJKLMNOP",
      uri: URI,
    }));
    const confirm = vi.fn<(previous: FormState, form: FormData) => Promise<FormState>>(
      async () => ({
        status: "error",
        fields: { code: "mfa_code_invalid" },
      }),
    );
    renderWithProviders(<SetupForm start={start} confirm={confirm} />);
    await userEvent.click(screen.getByRole("button", { name: "התחלה" }));
    expect(await screen.findByText("ABCD EFGH IJKL MNOP")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "הוספה ישירה לאפליקציה" })).toHaveAttribute(
      "href",
      URI,
    );
    // The sixth digit sends the code without a press of the button.
    await userEvent.type(screen.getByLabelText("קוד מהאפליקציה"), "123 456");
    expect(
      await screen.findByText("הקוד לא נכון או שכבר פג. נסו את הקוד הבא שמופיע באפליקציה."),
    ).toBeInTheDocument();
    expect(confirm).toHaveBeenCalledTimes(1);
    expect((confirm.mock.calls[0]?.[1] as FormData).get("code")).toBe("123 456");
  });

  it("says why setup could not start", async () => {
    const start = vi.fn(async (): Promise<SetupState> => ({
      status: "error",
      error: "rate_limited",
    }));
    renderWithProviders(<SetupForm start={start} confirm={vi.fn()} />);
    await userEvent.click(screen.getByRole("button", { name: "התחלה" }));
    expect(
      await screen.findByText("יותר מדי ניסיונות. נסו שוב בעוד כמה דקות."),
    ).toBeInTheDocument();
    // The toast shows inside the transition, a render before the button leaves its busy state.
    expect(await screen.findByRole("button", { name: "התחלה" })).toBeInTheDocument();
  });
});

describe("groupKey", () => {
  it("splits a key into groups of four", () => {
    expect(groupKey("ABCDEFGHIJ")).toBe("ABCD EFGH IJ");
    expect(groupKey("ABCD")).toBe("ABCD");
  });
});
