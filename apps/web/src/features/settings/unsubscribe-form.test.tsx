import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import type { FormState } from "@/features/auth/form-state";
import { renderWithProviders } from "@/test/render";

import { UnsubscribeForm } from "./unsubscribe-form";

const TOKEN = "t".repeat(32);

describe("UnsubscribeForm", () => {
  it("changes nothing until the button is pressed", async () => {
    const action = vi.fn<(previous: FormState, form: FormData) => Promise<FormState>>(async () => ({
      status: "done",
    }));
    renderWithProviders(<UnsubscribeForm token={TOKEN} what="announcements" action={action} />);
    expect(action).not.toHaveBeenCalled();
    expect(screen.getByText("לא נשלח לכם יותר מיילים עם עדכונים מהצוות.")).toBeInTheDocument();
    await userEvent.click(screen.getByRole("button", { name: "הפסקת המיילים" }));
    expect(await screen.findByRole("status")).toHaveTextContent("זהו, הפסקנו.");
    const form = action.mock.calls[0]?.[1];
    expect(form?.get("token")).toBe(TOKEN);
    expect(form?.get("what")).toBe("announcements");
  });

  it("points to settings when the link no longer works", async () => {
    const action = vi.fn(async (): Promise<FormState> => ({ status: "error", error: "generic" }));
    renderWithProviders(<UnsubscribeForm token={TOKEN} what="notifications" action={action} />);
    await userEvent.click(screen.getByRole("button", { name: "הפסקת המיילים" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("הקישור הזה כבר לא תקף.");
    expect(screen.getByRole("link", { name: "להגדרות" })).toHaveAttribute(
      "href",
      "/settings#notifications",
    );
  });
});
