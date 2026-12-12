import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import type { FormState } from "@/features/auth/form-state";
import { renderWithProviders } from "@/test/render";

import { DEFAULTS, settingsFromForm } from "./notification-settings";
import { NotificationsForm } from "./notifications-form";

describe("NotificationsForm", () => {
  it("shows a box per type and channel, filled from the stored settings", () => {
    renderWithProviders(
      <NotificationsForm
        settings={{ in_app: { ...DEFAULTS.in_app, like: false } }}
        action={vi.fn()}
      />,
    );
    expect(screen.getByRole("checkbox", { name: "לייק למתכון שלי: באתר" })).not.toBeChecked();
    expect(screen.getByRole("checkbox", { name: "מישהו התחיל לעקוב אחריי: באתר" })).toBeChecked();
    // Missing groups fall back to the defaults: pushes on except likes, emails off.
    expect(screen.getByRole("checkbox", { name: "מישהו התחיל לעקוב אחריי: פוש" })).toBeChecked();
    expect(screen.getByRole("checkbox", { name: "לייק למתכון שלי: פוש" })).not.toBeChecked();
    expect(screen.getByRole("checkbox", { name: "תגובה על מתכון שלי: מייל" })).not.toBeChecked();
  });

  it("submits every channel, the team updates and quiet hours", async () => {
    const action = vi.fn<(previous: FormState, form: FormData) => Promise<FormState>>(async () => ({
      status: "done",
    }));
    renderWithProviders(<NotificationsForm settings={DEFAULTS} action={action} />);
    await userEvent.click(screen.getByRole("checkbox", { name: "תגובה על מתכון שלי: באתר" }));
    await userEvent.click(screen.getByRole("checkbox", { name: "תגובה על מתכון שלי: מייל" }));
    await userEvent.click(screen.getByRole("checkbox", { name: "במייל" }));
    await userEvent.click(screen.getByRole("checkbox", { name: "הפעלת שעות שקט" }));
    await userEvent.click(screen.getByRole("button", { name: "שמירת ההתראות" }));
    expect(await screen.findByText("נשמר.")).toBeInTheDocument();
    const form = action.mock.calls[0]?.[1];
    const saved = form && settingsFromForm(form);
    expect(saved?.in_app).toEqual({ ...DEFAULTS.in_app, comment: false });
    expect(saved?.email).toEqual({ ...DEFAULTS.email, comment: true });
    expect(saved?.push).toEqual(DEFAULTS.push);
    expect(saved?.announcements).toEqual({ in_app: true, push: false, email: true });
    expect(saved?.quiet_hours).toMatchObject({ enabled: true, start: "22:00", end: "08:00" });
  });
});
