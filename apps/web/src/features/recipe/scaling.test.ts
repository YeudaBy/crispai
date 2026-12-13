import { describe, expect, it } from "vitest";

import { recipeFixture } from "@/test/fixtures";

import { formatAmount, scaleAmount, scaleRecipe } from "./scaling";

const amount = (min: number, max: number | null = null) => ({ min, max });

describe("scaleAmount", () => {
  // The same cases as the API's tests/unit/recipes/test_scaling.py, so the two stay in step.
  it.each([
    [200, "g", 2, 400, "g"],
    [200, "g", 0.5, 100, "g"],
    [750, "g", 2, 1.5, "kg"],
    [3, "piece", 0.5, 1.5, "piece"],
    [3, null, 0.5, 1.5, null],
    [1, "cup", 1.5, 1.5, "cup"],
    [1, "tsp", 3, 1, "tbsp"],
    [1, "tsp", 4, 4, "tsp"],
    [1, "tbsp", 4, 0.25, "cup"],
    [2, "tbsp", 3, 0.375, "cup"],
    [0.5, "cup", 0.25, 2, "tbsp"],
    [1, "pinch", 4, 4, "pinch"],
    [1, "g", 0.1, 0.5, "g"],
    [2, "lb", 1.5, 3, "lb"],
    [10, "oz", 2, 1.25, "lb"],
    [600, "ml", 2, 1.2, "l"],
  ])("%s %s × %s = %s %s", (min, code, factor, expected, expectedCode) => {
    expect(scaleAmount(amount(min), code, factor)).toEqual({
      amount: amount(expected),
      code: expectedCode,
    });
  });

  it("scales both ends of a range", () => {
    expect(scaleAmount(amount(2, 3), "cup", 2)).toEqual({ amount: amount(4, 6), code: "cup" });
  });

  it("drops the top of a range when rounding closes it", () => {
    expect(scaleAmount(amount(1, 1.1), "piece", 1)).toEqual({ amount: amount(1), code: "piece" });
  });
});

describe("formatAmount", () => {
  it.each([
    [amount(1.5), "1½"],
    [amount(0.5), "½"],
    [amount(0.25), "0.25"],
    [amount(0.375), "0.38"],
    [amount(1 / 3), "0.3"],
    [amount(2 / 3), "0.7"],
    [amount(12.5), "12½"],
    [amount(0.15), "0.15"],
    [amount(800), "800"],
    [amount(2, 3), "2–3"],
  ])("%o reads %s", (value, text) => {
    expect(formatAmount(value)).toBe(text);
  });
});

describe("scaleRecipe", () => {
  const recipe = (items: Parameters<typeof withItems>[0], language: "en" | "he" = "en") =>
    withItems(items, language);
  function withItems(
    items: {
      min: string;
      max?: string;
      code?: string;
      unitName?: string;
      name: string;
      note?: string;
    }[],
    language: "en" | "he",
  ) {
    const base = recipeFixture({ language });
    return {
      ...base,
      ingredient_sections: [
        {
          id: "s1",
          title: null,
          items: items.map((item, i) => ({
            ...base.ingredient_sections[0]!.items[0]!,
            id: `i${i}`,
            quantity: { min: item.min, max: item.max ?? null },
            unit: item.code ? { code: item.code, name: item.unitName ?? item.code } : null,
            name: item.name,
            note: item.note ?? null,
            display: "unchanged",
          })),
        },
      ],
    };
  }

  it("returns the same document when the servings do not change", () => {
    const doc = recipeFixture();
    expect(scaleRecipe(doc, 4)).toBe(doc);
  });

  it("scales amounts, picks plural unit names and rebuilds the line", () => {
    const doc = recipe([
      { min: "1", code: "cup", unitName: "cup", name: "flour" },
      { min: "400", code: "g", unitName: "g", name: "tomatoes", note: "diced" },
      { min: "2", name: "eggs" },
    ]);
    const scaled = scaleRecipe(doc, 8); // the fixture serves 4
    const lines = scaled.ingredient_sections[0]!.items;
    expect(scaled.servings.amount).toBe("8");
    expect(lines.map((l) => l.display)).toEqual([
      "2 cups flour",
      "800 g tomatoes, diced",
      "4 eggs",
    ]);
    expect(lines[0]!.quantity).toEqual({ min: "2", max: null });
    expect(lines[0]!.unit).toEqual({ code: "cup", name: "cups" });
  });

  it("names units in the recipe's own language", () => {
    const doc = recipe([{ min: "1", code: "tbsp", unitName: "כף", name: "שמן זית" }], "he");
    const line = scaleRecipe(doc, 8).ingredient_sections[0]!.items[0]!;
    expect(line.display).toBe("2 כפות שמן זית");
  });

  it("leaves lines with no amount alone", () => {
    const doc = recipeFixture();
    const parsley = { ...doc.ingredient_sections[0]!.items[3]!, quantity: null };
    const scaled = scaleRecipe(
      { ...doc, ingredient_sections: [{ id: "s1", title: null, items: [parsley] }] },
      2,
    );
    expect(scaled.ingredient_sections[0]!.items[0]).toBe(parsley);
  });
});
