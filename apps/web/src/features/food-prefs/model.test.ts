import { describe, expect, it } from "vitest";

import {
  allergenEnabled,
  conflicts,
  type FoodFacts,
  type FoodPreferences,
  hasPreferences,
  preferencesFromForm,
} from "./model";

const prefs = (over: Partial<FoodPreferences> = {}): FoodPreferences => ({
  diet: "omnivore",
  kosher: "none",
  allergens: [],
  hide_unsuitable: false,
  asked_at: "2026-12-16T10:00:00Z",
  ...over,
});

describe("conflicts", () => {
  const cake: FoodFacts = {
    allergens: ["dairy", "egg", "gluten"],
    diet_level: "vegetarian",
    kosher_class: "dairy",
  };
  const shrimp: FoodFacts = {
    allergens: ["shellfish"],
    diet_level: "pescatarian",
    kosher_class: "not_kosher",
  };
  const chickenInButter: FoodFacts = {
    allergens: ["dairy"],
    diet_level: "omnivore",
    kosher_class: "meat_and_dairy",
  };

  it("says nothing to people who chose nothing", () => {
    expect(conflicts(cake, prefs())).toEqual([]);
    expect(conflicts(cake, null)).toEqual([]);
    expect(hasPreferences(prefs())).toBe(false);
  });

  it("names only the allergens they chose", () => {
    expect(conflicts(cake, prefs({ allergens: ["egg", "peanuts"] }))).toEqual([
      { kind: "allergen", code: "egg" },
    ]);
  });

  it("checks the diet", () => {
    expect(conflicts(cake, prefs({ diet: "vegan" }))).toEqual([{ kind: "diet", diet: "vegan" }]);
    expect(conflicts(shrimp, prefs({ diet: "pescatarian" }))).toEqual([]);
    expect(conflicts(shrimp, prefs({ diet: "vegetarian" }))).toEqual([
      { kind: "diet", diet: "vegetarian" },
    ]);
  });

  it("checks kosher, and meat with dairy only for people who keep them apart", () => {
    expect(conflicts(shrimp, prefs({ kosher: "kosher" }))).toEqual([
      { kind: "kosher", reason: "not_kosher" },
    ]);
    expect(conflicts(chickenInButter, prefs({ kosher: "kosher" }))).toEqual([]);
    expect(conflicts(chickenInButter, prefs({ kosher: "kosher_separate" }))).toEqual([
      { kind: "kosher", reason: "meat_and_dairy" },
    ]);
  });

  it("passes recipes whose facts aren't worked out yet", () => {
    expect(
      conflicts(
        { allergens: [], diet_level: null, kosher_class: null },
        prefs({ diet: "vegan", kosher: "kosher" }),
      ),
    ).toEqual([]);
    expect(conflicts(undefined, prefs({ diet: "vegan" }))).toEqual([]);
  });
});

describe("preferencesFromForm", () => {
  it("reads the choices and drops shellfish for kosher kitchens", () => {
    const form = new FormData();
    form.set("diet", "vegetarian");
    form.set("kosher", "kosher");
    form.append("allergens", "shellfish");
    form.append("allergens", "sesame");
    expect(preferencesFromForm(form)).toEqual({
      diet: "vegetarian",
      kosher: "kosher",
      allergens: ["sesame"],
      hide_unsuitable: false,
    });
  });

  it("falls back to no limits for unknown values", () => {
    const form = new FormData();
    form.set("diet", "carnivore");
    form.set("hide_unsuitable", "on");
    expect(preferencesFromForm(form)).toMatchObject({
      diet: "omnivore",
      kosher: "none",
      hide_unsuitable: true,
    });
  });

  it("enables shellfish only without kosher", () => {
    expect(allergenEnabled("shellfish", "none")).toBe(true);
    expect(allergenEnabled("shellfish", "kosher_separate")).toBe(false);
    expect(allergenEnabled("egg", "kosher")).toBe(true);
  });
});
