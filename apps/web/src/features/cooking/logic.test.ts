import { describe, expect, it } from "vitest";

import { recipeFixture } from "@/test/fixtures";

import { keyAction, swipeAction, tapAction } from "./input";
import { DEFAULT_PREFS, parsePrefs, pinchFont, stepFont } from "./prefs";
import { clampStep, FRESH, parseSession, RESUME_WINDOW_MS, shouldOfferResume } from "./session";
import { cookingSteps } from "./steps";

describe("input mapping", () => {
  it.each([
    [" ", "ltr", "next"], ["PageDown", "ltr", "next"], ["PageUp", "ltr", "prev"],
    ["ArrowRight", "ltr", "next"], ["ArrowLeft", "ltr", "prev"],
    ["ArrowRight", "rtl", "prev"], ["ArrowLeft", "rtl", "next"],
    ["a", "ltr", null],
  ] as const)("key %j in %s -> %s", (key, dir, action) => {
    expect(keyAction(key, dir)).toBe(action);
  }); // prettier-ignore

  it("tap zones are the outer thirds, mirrored in RTL", () => {
    expect(tapAction(50, 900, "ltr")).toBe("prev");
    expect(tapAction(850, 900, "ltr")).toBe("next");
    expect(tapAction(450, 900, "ltr")).toBeNull();
    expect(tapAction(50, 900, "rtl")).toBe("next");
    expect(tapAction(850, 900, "rtl")).toBe("prev");
    expect(tapAction(10, 0, "ltr")).toBeNull();
  });

  it("swipes need distance and must be mostly horizontal", () => {
    expect(swipeAction(-120, 10, "ltr")).toBe("next");
    expect(swipeAction(120, 10, "ltr")).toBe("prev");
    expect(swipeAction(120, 10, "rtl")).toBe("next");
    expect(swipeAction(-30, 0, "ltr")).toBeNull(); // too short
    expect(swipeAction(-100, 90, "ltr")).toBeNull(); // scrolling, not swiping
  });
});

describe("session", () => {
  const now = 10 * RESUME_WINDOW_MS;
  it("offers resume only for recent sessions past the first step", () => {
    expect(shouldOfferResume({ step: 2, updatedAt: now - 1000 }, 5, now)).toBe(true);
    expect(shouldOfferResume({ step: 0, updatedAt: now }, 5, now)).toBe(false);
    expect(shouldOfferResume({ step: 5, updatedAt: now }, 5, now)).toBe(false); // finished
    expect(shouldOfferResume({ step: 2, updatedAt: now - RESUME_WINDOW_MS - 1 }, 5, now)).toBe(
      false,
    );
  });

  it("validates stored data and clamps steps", () => {
    expect(parseSession({ step: 3, updatedAt: 1 })).toEqual({ step: 3, updatedAt: 1 });
    expect(parseSession({ step: "3" })).toEqual(FRESH);
    expect(parseSession(null)).toEqual(FRESH);
    expect(clampStep(-5, 4)).toBe(-1);
    expect(clampStep(9, 4)).toBe(4);
  });
});

describe("prefs", () => {
  it("validates and steps through font sizes", () => {
    expect(parsePrefs({ fontSize: 40, theme: "contrast" })).toEqual({
      fontSize: 40,
      theme: "contrast",
    });
    expect(parsePrefs({ fontSize: 99, theme: "neon" })).toEqual(DEFAULT_PREFS);
    expect(stepFont(28, 1)).toBe(32);
    expect(stepFont(48, 1)).toBe(48);
    expect(stepFont(24, -1)).toBe(24);
  });

  it("keeps a pinched size between the stops, and steps on from there", () => {
    expect(parsePrefs({ fontSize: 37, theme: "auto" }).fontSize).toBe(37);
    expect(parsePrefs({ fontSize: 10, theme: "auto" }).fontSize).toBe(DEFAULT_PREFS.fontSize);
    expect(stepFont(37, 1)).toBe(40);
    expect(stepFont(37, -1)).toBe(32);
    expect(stepFont(60, 1)).toBe(60); // past the last stop: the button stays put
    expect(stepFont(60, -1)).toBe(48);
    expect(stepFont(20, -1)).toBe(20);
  });

  it("follows the fingers' spread within the limits", () => {
    expect(pinchFont(28, 100, 150)).toBe(42);
    expect(pinchFont(28, 100, 50)).toBe(20); // never smaller than 20
    expect(pinchFont(40, 100, 400)).toBe(72); // never larger than 72
  });
});

describe("cookingSteps", () => {
  it("flattens sections and resolves each step's ingredients", () => {
    const steps = cookingSteps(recipeFixture());
    expect(steps.map((s) => [s.number, s.sectionTitle])).toEqual([
      [1, null],
      [2, null],
      [3, "To serve"],
    ]);
    expect(steps[0]?.ingredients.map((i) => i.display)).toEqual([
      "2 tbsp olive oil",
      "800 g tomatoes",
    ]);
    expect(steps[2]?.ingredients.map((i) => i.id)).toEqual(["i4"]);
  });

  it("carries the author's time for a step", () => {
    const recipe = recipeFixture();
    Object.assign(recipe.step_sections[0]!.steps[1]!, { minutes: 60, time_kind: "rest" });
    expect(cookingSteps(recipe).map((s) => s.time)).toEqual([
      null,
      { minutes: 60, kind: "rest" },
      null,
    ]);
  });
});
