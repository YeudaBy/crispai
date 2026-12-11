import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import type { FormState } from "@/features/auth/form-state";
import { renderWithProviders } from "@/test/render";

import { ALL_ON, settingsFromForm } from "./notification-settings";
import { NotificationsForm } from "./notifications-form";

describe("NotificationsForm", () => {
  it("shows every type on unless turned off", () => {
    renderWithProviders(
      <NotificationsForm
        settings={{ in_app: { ...ALL_ON.in_app!, like: false } }}
        action={vi.fn()}
      />,
    );
    expect(screen.getByRole("checkbox", { name: "לייק למתכון שלי" })).not.toBeChecked();
    expect(screen.getByRole("checkbox", { name: "מישהו התחיל לעקוב אחריי" })).toBeChecked();
    expect(screen.getAllByRole("checkbox")).toHaveLength(7);
  });

  it("submits the whole set, with unchecked types off", async () => {
    const action = vi.fn<(previous: FormState, form: FormData) => Promise<FormState>>(async () => ({
      status: "done",
    }));
    renderWithProviders(<NotificationsForm settings={ALL_ON} action={action} />);
    await userEvent.click(screen.getByRole("checkbox", { name: "תגובה על מתכון שלי" }));
    await userEvent.click(screen.getByRole("button", { name: "שמירת ההתראות" }));
    expect(await screen.findByText("נשמר.")).toBeInTheDocument();
    const form = action.mock.calls[0]?.[1];
    expect(form && settingsFromForm(form).in_app).toEqual({
      follow: true,
      like: true,
      comment: false,
      reply: true,
      mention: true,
      fork: true,
      cooked: true,
    });
  });
});
