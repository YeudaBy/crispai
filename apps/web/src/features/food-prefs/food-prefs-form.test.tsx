import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import type { FormState } from "@/features/auth/form-state";
import { renderWithProviders } from "@/test/render";

import { FoodPrefsForm } from "./food-prefs-form";
import { preferencesFromForm } from "./model";

const ALLERGENS = [
  { code: "gluten", name: "גלוטן", kind: "allergen" },
  { code: "shellfish", name: "רכיכות וסרטנים", kind: "allergen" },
  { code: "fava", name: "פול (פביזם)", kind: "sensitivity" },
] as const;

type Action = (previous: FormState, form: FormData) => Promise<FormState>;

describe("FoodPrefsForm", () => {
  it("starts new people at keeps kosher, with shellfish off and a skip", () => {
    renderWithProviders(
      <FoodPrefsForm
        mode="welcome"
        initial={null}
        allergens={[...ALLERGENS]}
        next="/welcome"
        action={vi.fn()}
        skipAction={vi.fn()}
      />,
    );
    expect(screen.getByRole("radio", { name: "שומר/ת כשרות" })).toBeChecked();
    expect(screen.getByRole("radio", { name: "אוכל/ת הכול" })).toBeChecked();
    expect(screen.getByRole("checkbox", { name: "רכיכות וסרטנים" })).toBeDisabled();
    expect(screen.getByRole("button", { name: "דילוג, אחליט אחר כך" })).toBeInTheDocument();
    expect(screen.queryByRole("switch")).not.toBeInTheDocument();
  });

  it("offers shellfish once kosher is off, and sends the choices", async () => {
    const action = vi.fn<Action>(async () => ({ status: "done" }));
    renderWithProviders(
      <FoodPrefsForm
        mode="welcome"
        initial={null}
        allergens={[...ALLERGENS]}
        next="/welcome"
        action={action}
        skipAction={vi.fn()}
      />,
    );
    await userEvent.click(screen.getByRole("radio", { name: "לא שומר/ת כשרות" }));
    await userEvent.click(screen.getByRole("checkbox", { name: "רכיכות וסרטנים" }));
    await userEvent.click(screen.getByRole("checkbox", { name: "פול (פביזם)" }));
    await userEvent.click(screen.getByRole("radio", { name: "צמחוני + דגים" }));
    await userEvent.click(screen.getByRole("button", { name: "שמירה והמשך" }));
    const form = action.mock.calls[0]?.[1];
    expect(form?.get("next")).toBe("/welcome");
    expect(form && preferencesFromForm(form)).toEqual({
      diet: "pescatarian",
      kosher: "none",
      allergens: ["shellfish", "fava"],
      hide_unsuitable: false,
    });
  });

  it("shows saved choices and the hide switch in settings", () => {
    renderWithProviders(
      <FoodPrefsForm
        mode="settings"
        initial={{
          diet: "vegan",
          kosher: "none",
          allergens: ["gluten"],
          hide_unsuitable: true,
          asked_at: "2026-12-16T10:00:00Z",
        }}
        allergens={[...ALLERGENS]}
        action={vi.fn()}
      />,
    );
    expect(screen.getByRole("radio", { name: "טבעוני" })).toBeChecked();
    expect(screen.getByRole("radio", { name: "לא שומר/ת כשרות" })).toBeChecked();
    expect(screen.getByRole("checkbox", { name: "גלוטן" })).toBeChecked();
    expect(screen.getByRole("switch", { name: /להסתיר מתכונים/ })).toBeChecked();
    expect(screen.queryByRole("button", { name: "דילוג, אחליט אחר כך" })).not.toBeInTheDocument();
  });
});
