import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

const signIn = vi.fn();
vi.mock("./actions", () => ({ signIn: (...args: unknown[]) => signIn(...args) }));

const { SignInForm } = await import("./sign-in-form");

describe("SignInForm", () => {
  it("submits credentials with the return path and shows the error it gets back", async () => {
    signIn.mockResolvedValue({
      status: "error",
      error: "invalid_credentials",
      values: { login: "noa@example.com" },
    });
    renderWithProviders(<SignInForm next="/r/abc" />);

    await userEvent.type(screen.getByLabelText("אימייל או שם משתמש"), "noa@example.com");
    await userEvent.type(screen.getByLabelText("סיסמה"), "wrong password");
    await userEvent.click(screen.getByRole("button", { name: "התחברות" }));

    // Errors show as a toast.
    expect(await screen.findByText("האימייל, שם המשתמש או הסיסמה שגויים.")).toBeInTheDocument();
    const form = signIn.mock.calls[0]?.[1] as FormData;
    expect(form.get("login")).toBe("noa@example.com");
    expect(form.get("password")).toBe("wrong password");
    expect(form.get("next")).toBe("/r/abc");
    expect(screen.getByLabelText("אימייל או שם משתמש")).toHaveValue("noa@example.com");
  });

  it("can reveal the password", async () => {
    renderWithProviders(<SignInForm next="/" />);
    const password = screen.getByLabelText("סיסמה");
    expect(password).toHaveAttribute("type", "password");
    await userEvent.click(screen.getByRole("button", { name: "הצגת הסיסמה" }));
    expect(password).toHaveAttribute("type", "text");
  });
});
