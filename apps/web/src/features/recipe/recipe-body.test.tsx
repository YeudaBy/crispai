import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import { recipeFixture } from "@/test/fixtures";
import { renderWithProviders } from "@/test/render";

import { RecipeBody } from "./recipe-body";

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
  usePathname: () => "/r/1-x",
}));
vi.mock("@/lib/api/browser", () => ({ browserApi: { GET: vi.fn(), POST: vi.fn() } }));

describe("RecipeBody", () => {
  it("shows ingredients first on phones and switches to the steps", async () => {
    renderWithProviders(<RecipeBody initial={recipeFixture()} />);
    const ingredients = document.getElementById("ingredients-panel")!;
    const steps = document.getElementById("steps-panel")!;
    expect(screen.getByRole("tab", { name: "מצרכים" })).toHaveAttribute("aria-selected", "true");
    expect(ingredients.className).not.toContain("max-lg:hidden");
    expect(steps.className).toContain("max-lg:hidden");

    await userEvent.click(screen.getByRole("tab", { name: /שלבים/ }));
    expect(ingredients.className).toContain("max-lg:hidden");
    expect(steps.className).not.toContain("max-lg:hidden");
  });

  it("has one start button for wide screens and one in the phone's bottom bar", () => {
    renderWithProviders(<RecipeBody initial={recipeFixture()} />);
    expect(screen.getAllByRole("link", { name: /מתחילים להכין/ })).toHaveLength(2);
    expect(screen.getAllByRole("button", { name: "הוספת מה שחסר לרשימה" })).toHaveLength(2);
  });
});
