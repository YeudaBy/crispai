import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

const changePassword = vi.fn();
vi.mock("./actions", () => ({
  changePassword: (...args: unknown[]) => changePassword(...args),
}));

const { PasswordForm } = await import("./password-form");

describe("PasswordForm", () => {
  it("shows a wrong current password next to that field", async () => {
    changePassword.mockResolvedValue({
      status: "error",
      fields: { current_password: "invalid_password" },
    });
    renderWithProviders(<PasswordForm />);
    await userEvent.type(screen.getByLabelText("הסיסמה הנוכחית"), "old one");
    await userEvent.type(screen.getByLabelText("סיסמה חדשה"), "a much longer passphrase");
    await userEvent.click(screen.getByRole("button", { name: "שינוי סיסמה" }));

    const form = changePassword.mock.calls[0]?.[1] as FormData;
    expect(form.get("current_password")).toBe("old one");
    expect(form.get("new_password")).toBe("a much longer passphrase");
    expect(await screen.findByText("הסיסמה הנוכחית שגויה.")).toBeInTheDocument();
  });

  it("clears the fields and confirms once it is saved", async () => {
    changePassword.mockResolvedValue({ status: "done" });
    renderWithProviders(<PasswordForm />);
    await userEvent.type(screen.getByLabelText("הסיסמה הנוכחית"), "old one");
    await userEvent.type(screen.getByLabelText("סיסמה חדשה"), "a much longer passphrase");
    await userEvent.click(screen.getByRole("button", { name: "שינוי סיסמה" }));
    expect(await screen.findByText("הסיסמה עודכנה.")).toBeInTheDocument();
    expect(screen.getByLabelText("הסיסמה הנוכחית")).toHaveValue("");
  });
});
