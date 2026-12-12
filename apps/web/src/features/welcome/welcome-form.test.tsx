import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import type { FormState } from "@/features/auth/form-state";
import { welcomeSettingsFromForm } from "@/features/settings/notification-settings";
import { renderWithProviders } from "@/test/render";

import { WelcomeForm } from "./welcome-form";

describe("WelcomeForm", () => {
  it("starts with nothing extra turned on and lets people skip", async () => {
    renderWithProviders(<WelcomeForm next="/r/abc" visibility="followers" action={vi.fn()} />);
    expect(
      screen.getByRole("checkbox", { name: "מייל כשמגיבים על מתכון שלי או עונים לי" }),
    ).not.toBeChecked();
    expect(screen.getByRole("radio", { name: "רק מי שעוקב אחריי" })).toBeChecked();
    expect(screen.getByRole("link", { name: "דילוג, אחליט אחר כך" })).toHaveAttribute(
      "href",
      "/r/abc",
    );
    // jsdom has no push support: the switch explains instead of offering a button.
    expect(await screen.findByText(/לא תומך בהתראות פוש/)).toBeInTheDocument();
  });

  it("sends the choices, the activity setting and where to go next", async () => {
    const action = vi.fn<(previous: FormState, form: FormData) => Promise<FormState>>(async () => ({
      status: "done",
    }));
    renderWithProviders(<WelcomeForm next="/" visibility="followers" action={action} />);
    await userEvent.click(
      screen.getByRole("checkbox", { name: "מייל כשמגיבים על מתכון שלי או עונים לי" }),
    );
    await userEvent.click(screen.getByRole("checkbox", { name: "במייל" }));
    await userEvent.click(screen.getByRole("radio", { name: "כולם, בלי השם שלי" }));
    await userEvent.click(screen.getByRole("button", { name: "שמירה והמשך" }));
    const form = action.mock.calls[0]?.[1];
    expect(form?.get("activity_visibility")).toBe("anonymous");
    expect(form?.get("next")).toBe("/");
    const settings = form && welcomeSettingsFromForm(form);
    expect(settings?.announcements).toEqual({ in_app: true, push: false, email: true });
    expect(settings?.email).toMatchObject({ comment: true, reply: true, like: false });
  });
});
