import { screen, within } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { recipeFixture } from "@/test/fixtures";
import { renderWithProviders } from "@/test/render";

import { FactsCard } from "./facts-card";

describe("FactsCard", () => {
  it("shows the total, difficulty and servings with what each is", () => {
    const recipe = recipeFixture();
    recipe.times = { prep_minutes: 20, cook_minutes: null, rest_minutes: null, total_minutes: 75 };
    recipe.difficulty = "easy";
    recipe.servings = { ...recipe.servings, amount: "4", unit: "servings" };
    renderWithProviders(<FactsCard recipe={recipe} />);
    const terms = screen.getAllByRole("term").map((el) => el.textContent);
    const values = screen.getAllByRole("definition").map((el) => el.textContent);
    expect(terms).toEqual(["זמן כולל", "קושי", "מנות"]);
    expect(values).toEqual(["שעה ו-15 דק׳", "קל", "4"]);
  });

  it("splits the time into prep, waiting and cooking", () => {
    const recipe = recipeFixture();
    recipe.times = { prep_minutes: 10, cook_minutes: 25, rest_minutes: null, total_minutes: 50 };
    renderWithProviders(<FactsCard recipe={recipe} />);
    const bar = screen.getByRole("figure", { name: "חלוקת הזמן" });
    const parts = within(bar)
      .getAllByRole("listitem")
      .map((el) => el.textContent);
    expect(parts).toEqual(["10 דק׳הכנה", "15 דק׳המתנה", "25 דק׳בישול/אפייה"]);
  });

  it("leaves the bar out when the time has one part", () => {
    const recipe = recipeFixture();
    recipe.times = { prep_minutes: 30, cook_minutes: null, rest_minutes: null, total_minutes: 30 };
    renderWithProviders(<FactsCard recipe={recipe} />);
    expect(screen.queryByRole("figure")).not.toBeInTheDocument();
  });
});
