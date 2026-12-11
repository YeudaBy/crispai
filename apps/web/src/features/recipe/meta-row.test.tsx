import { screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { recipeFixture } from "@/test/fixtures";
import { renderWithProviders } from "@/test/render";

import { MetaRow } from "./meta-row";

describe("MetaRow", () => {
  it("shows each number with what it is under it", () => {
    const recipe = recipeFixture();
    recipe.times = { prep_minutes: 20, cook_minutes: null, rest_minutes: null, total_minutes: 75 };
    recipe.difficulty = "easy";
    recipe.servings = { ...recipe.servings, amount: "4", unit: "servings" };
    renderWithProviders(<MetaRow recipe={recipe} />);
    const terms = screen.getAllByRole("term").map((el) => el.textContent);
    const values = screen.getAllByRole("definition").map((el) => el.textContent);
    expect(terms).toEqual(["הכנה", "סה״כ", "קושי", "מנות"]);
    expect(values).toEqual(["20 דק׳", "שעה ו-15 דק׳", "קל", "4"]);
  });
});
