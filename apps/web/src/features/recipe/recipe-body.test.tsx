import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import { recipeFixture } from "@/test/fixtures";
import { renderWithProviders } from "@/test/render";

import { browserApi } from "@/lib/api/browser";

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

  it("shows the time the author gave a step", () => {
    const recipe = recipeFixture();
    Object.assign(recipe.step_sections[0]!.steps[0]!, { minutes: 60, time_kind: "rest" });
    renderWithProviders(<RecipeBody initial={recipe} />);
    expect(screen.getByText("המתנה: שעה")).toBeInTheDocument();
  });

  it("has one start button for wide screens and one in the phone's bottom bar", () => {
    renderWithProviders(<RecipeBody initial={recipeFixture()} />);
    expect(screen.getAllByRole("link", { name: /מתחילים להכין/ })).toHaveLength(2);
    expect(screen.getAllByRole("button", { name: "הוספת מה שחסר לרשימה" })).toHaveLength(2);
  });

  it("scales the amounts in the browser when the servings change", async () => {
    const base = recipeFixture(); // serves 4
    const oil = {
      ...base.ingredient_sections[0]!.items[0]!,
      quantity: { min: "2", max: null },
      unit: { code: "tbsp", name: "tbsp" },
      name: "olive oil",
    };
    const initial = { ...base, ingredient_sections: [{ id: "s1", title: null, items: [oil] }] };
    renderWithProviders(<RecipeBody initial={initial} />);
    const panel = document.getElementById("ingredients-panel")!;
    expect(panel).toHaveTextContent("2 tbsp olive oil");

    const more = screen.getByRole("button", { name: "יותר מנות" });
    for (let i = 0; i < 4; i++) await userEvent.click(more); // 4 -> 8 servings
    expect(panel).toHaveTextContent("0.25 cup olive oil"); // 4 tbsp reads better as a cup measure
    expect(browserApi.GET).not.toHaveBeenCalled();
  });

  it("shows a step's photo under its text, described for screen readers", () => {
    const recipe = recipeFixture();
    recipe.step_sections[0]!.steps[1]!.media = {
      media_id: "media-2",
      kind: "image",
      url: "/media/u/a/c/lg.webp",
      urls: { md: "/media/u/a/c/md.webp", lg: "/media/u/a/c/lg.webp" },
      width: 1600,
      height: 1200,
    };
    renderWithProviders(<RecipeBody initial={recipe} />);
    const photo = screen.getByRole("img", { name: "תמונה לשלב 2" });
    expect(photo).toHaveAttribute("src", "/media/u/a/c/md.webp");
    expect(document.querySelector("video")).toBeNull();
  });
  it("shows the catalog drawing next to a linked ingredient", () => {
    const recipe = recipeFixture();
    Object.assign(recipe.ingredient_sections[0]!.items[1]!, {
      ingredient: {
        id: "c1",
        slug: "tomato",
        name: "tomato",
        name_plural: null,
        category: "vegetables",
        image_url: "https://api.example/v1/ingredients/images/tomato.svg?v=1",
      },
      match_source: "auto",
    });
    renderWithProviders(<RecipeBody initial={recipe} />);
    const drawings = document.querySelectorAll('#ingredients-panel img[src*="tomato.svg"]');
    expect(drawings).toHaveLength(1);
    expect(drawings[0]).toHaveAttribute("alt", "");
  });
});
