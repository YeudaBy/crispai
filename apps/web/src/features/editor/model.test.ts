import { describe, expect, it } from "vitest";

import { recipeFixture } from "@/test/fixtures";

import {
  buildRecipeIn,
  formatHoursMinutes,
  isSectionHeader,
  parseLinks,
  splitSteps,
  stepsNeedingTimers,
  timerMinutes,
  toForm,
} from "./model";

const parsedFrom = (lines: string[], section: string | null = null) =>
  lines.map((raw_text) => ({
    section,
    raw_text,
    quantity: null,
    unit_code: null,
    name: raw_text,
    note: null,
    optional: false,
    confidence: 1,
  }));

describe("editor model", () => {
  it("renders the document as editable text", () => {
    const form = toForm(recipeFixture());
    expect(form.ingredients.split("\n")).toEqual([
      "2 tbsp olive oil",
      "800 g tomatoes",
      "6 eggs",
      "parsley",
    ]);
    expect(form.steps).toBe(
      [
        "Heat the oil and simmer the tomatoes 10 minutes.",
        "Crack in the eggs, cover, cook 6 minutes.",
        "",
        "To serve:",
        "Sprinkle with parsley.",
      ].join("\n"),
    );
    expect(form.servingsAmount).toBe("4");
    expect(form.tags).toBe("eggs");
  });

  it("detects section headers in Hebrew and English", () => {
    expect(isSectionHeader("לרוטב:")).toBe("לרוטב");
    expect(isSectionHeader("# Glaze:")).toBe("Glaze");
    expect(isSectionHeader("2 cups flour")).toBeNull();
  });

  it("splits steps into sections and strips numbering", () => {
    expect(splitSteps("1. Mix\n2) Bake\n\nלהגשה:\n- לפזר")).toEqual([
      { title: null, steps: ["Mix", "Bake"] },
      { title: "להגשה", steps: ["לפזר"] },
    ]);
  });

  it("keeps ids, timers and links for unchanged lines", () => {
    const previous = recipeFixture();
    const form = toForm(previous);
    form.steps = form.steps.replace("Sprinkle with parsley.", "Sprinkle with parsley and serve.");
    const body = buildRecipeIn({
      form,
      previous,
      parsed: parsedFrom(["2 tbsp olive oil", "800 g tomatoes", "6 eggs", "parsley"]),
      detected: new Map(),
    });
    const items = body.ingredient_sections?.[0]?.items ?? [];
    expect(items.map((i) => i.id)).toEqual(["i1", "i2", "i3", "i4"]);
    const [first, second] = body.step_sections?.[0]?.steps ?? [];
    expect(first?.id).toBe("st1");
    expect(first?.ingredient_ids).toEqual(["i1", "i2"]);
    expect(second?.timers?.[0]?.duration_seconds).toBe(360);
    // The edited step is new: temporary-less, no links, timers from detection.
    const edited = body.step_sections?.[1]?.steps?.[0];
    expect(edited?.id).toBeUndefined();
    expect(edited?.ingredient_ids).toEqual([]);
    expect(stepsNeedingTimers(form, previous)).toEqual(["Sprinkle with parsley and serve."]);
  });

  it("gives new ingredients temporary ids and drops links to removed ones", () => {
    const previous = recipeFixture();
    const form = toForm(previous);
    const body = buildRecipeIn({
      form,
      previous,
      parsed: parsedFrom(["3 tbsp olive oil", "800 g tomatoes"]),
      detected: new Map(),
    });
    const ids = body.ingredient_sections?.[0]?.items?.map((i) => i.id) ?? [];
    expect(ids[0]).toMatch(/^tmp_/);
    expect(ids[1]).toBe("i2");
    expect(body.step_sections?.[0]?.steps?.[0]?.ingredient_ids).toEqual(["i2"]);
  });

  it("turns detected timers into timers on new steps", () => {
    const previous = recipeFixture({ step_sections: [] });
    const form = { ...toForm(previous), steps: "Bake 25 minutes" };
    const body = buildRecipeIn({
      form,
      previous,
      parsed: [],
      detected: new Map([
        [
          "Bake 25 minutes",
          [{ duration_seconds: 1500, max_seconds: null, start: 5, end: 15, text: "25 minutes" }],
        ],
      ]),
    });
    expect(body.step_sections?.[0]?.steps?.[0]?.timers).toEqual([
      { label: null, duration_seconds: 1500 },
    ]);
  });

  it("normalizes numbers, tags and source", () => {
    const previous = recipeFixture();
    const form = {
      ...toForm(previous),
      servingsAmount: "abc",
      prep: "",
      tags: "חורף, מרק, חורף",
      sourceUrl: "not a url",
    };
    const body = buildRecipeIn({ form, previous, parsed: [], detected: new Map() });
    expect(body.servings?.amount).toBe("4");
    expect(body.times?.prep_minutes).toBeNull();
    expect(body.tags).toEqual(["חורף", "מרק"]);
    expect(body.source?.url).toBeNull();
  });

  it("adds up step timers for the time estimate", () => {
    // fixture: 600 s + 360 s
    expect(timerMinutes(recipeFixture())).toBe(16);
    expect(formatHoursMinutes(84)).toBe("1:24");
    expect(formatHoursMinutes(25)).toBe("0:25");
  });

  it("keeps up to five distinct web links", () => {
    expect(
      parseLinks(
        "https://youtu.be/abc\nnot a link\nhttps://youtu.be/abc  https://tiktok.com/@a/video/1",
      ),
    ).toEqual(["https://youtu.be/abc", "https://tiktok.com/@a/video/1"]);
  });
});
