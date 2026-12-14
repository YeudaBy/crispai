import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import type { FormState } from "@/features/auth/form-state";
import { renderWithProviders } from "@/test/render";

import { IngredientReviewCard } from "./ingredient-card";

const flour = {
  id: "c-flour",
  slug: "flour",
  name: "קמח",
  name_plural: null,
  category: "baking",
  image_url: "https://api.example/v1/ingredients/images/flour.svg?v=1",
  pending: false,
};

const suggestion = {
  id: "s-1",
  slug: "user-abc",
  names: { he: "קמח כוסמין מלא" },
  category: null,
  status: "pending" as const,
  created_at: "2026-12-14T08:00:00Z",
  created_by: {
    id: "u-1",
    handle: "dana",
    display_name: "Dana Levi",
    avatar_url: null,
    default_avatar: "carrot",
  },
  lines: 2,
  similar: [flour],
};

const categories = [
  { code: "baking", name: "אפייה", image_url: "https://api.example/c.svg" },
  { code: "herbs", name: "עשבי תיבול", image_url: "https://api.example/h.svg" },
];

function setup() {
  const done = (key: string) =>
    vi.fn<(previous: FormState, form: FormData) => Promise<FormState>>(async () => ({
      status: "done",
      values: { done: key },
    }));
  const actions = { approve: done("approved"), reject: done("merged") };
  renderWithProviders(
    <IngredientReviewCard
      suggestion={suggestion as never}
      categories={categories}
      actions={actions}
    />,
  );
  return actions;
}

describe("IngredientReviewCard", () => {
  it("shows who added it and how many lines use it", () => {
    setup();
    expect(screen.getByRole("heading", { name: "קמח כוסמין מלא" })).toBeInTheDocument();
    expect(screen.getByText(/Dana Levi/)).toBeInTheDocument();
    expect(screen.getByText(/בשימוש ב־2 שורות/)).toBeInTheDocument();
  });

  it("approves with the names and category staff set", async () => {
    const actions = setup();
    await userEvent.type(screen.getByLabelText("שם באנגלית"), "whole spelt flour");
    await userEvent.selectOptions(screen.getByLabelText("קטגוריה"), "baking");
    await userEvent.click(screen.getByRole("button", { name: "לאשר" }));
    expect(await screen.findByText("הרכיב נוסף לרשימה לכולם.")).toBeInTheDocument();
    const form = actions.approve.mock.calls[0]?.[1];
    expect(form?.get("name_he")).toBe("קמח כוסמין מלא");
    expect(form?.get("name_en")).toBe("whole spelt flour");
    expect(form?.get("category")).toBe("baking");
  });

  it("turns it down and moves its lines to a similar ingredient", async () => {
    const actions = setup();
    await userEvent.click(screen.getByRole("radio", { name: "קמח" }));
    await userEvent.click(screen.getByRole("button", { name: "לא להוסיף" }));
    expect(
      await screen.findByText("הרכיב לא נוסף, והשורות שלו קושרו לרכיב שבחרתם."),
    ).toBeInTheDocument();
    expect(actions.reject.mock.calls[0]?.[1]?.get("merge_into_id")).toBe("c-flour");
  });
});
