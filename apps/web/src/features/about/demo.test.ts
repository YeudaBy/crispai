import { describe, expect, it } from "vitest";

import { clampServings, clock, DEMO_INGREDIENTS, demoLine } from "./demo";

const byName = (name: string) => DEMO_INGREDIENTS.find((i) => i.name === name)!;

describe("servings demo", () => {
  it("shows the recipe as written for four", () => {
    expect(DEMO_INGREDIENTS.map((i) => demoLine(i, 4))).toEqual([
      "2 כפות שמן זית",
      "1 בצל",
      "800 גרם עגבניות מרוסקות",
      "1 כפית כמון",
      "6 ביצים",
    ]);
  });

  it("scales with the recipe page's rules: kilograms past 1000 g, fractions you can measure", () => {
    expect(demoLine(byName("עגבניות מרוסקות"), 6)).toBe('1.2 ק"ג עגבניות מרוסקות');
    expect(demoLine(byName("כמון"), 6)).toBe("1.5 כפיות כמון");
    expect(demoLine(byName("ביצים"), 2)).toBe("3 ביצים");
  });

  it("keeps servings between 1 and 12", () => {
    expect(clampServings(0)).toBe(1);
    expect(clampServings(13)).toBe(12);
    expect(clampServings(5)).toBe(5);
  });
});

describe("clock", () => {
  it("formats minutes and seconds and never goes below zero", () => {
    expect(clock(720)).toBe("12:00");
    expect(clock(61.2)).toBe("1:02");
    expect(clock(-3)).toBe("0:00");
  });
});
