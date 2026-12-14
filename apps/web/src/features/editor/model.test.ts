import { describe, expect, it } from "vitest";

import { recipeFixture } from "@/test/fixtures";

import {
  buildRecipeIn,
  isSectionHeader,
  parseLinks,
  renameStepTime,
  rollUpStepTimes,
  splitSteps,
  stepsNeedingTimers,
  timerMinutes,
  toForm,
  withStepMedia,
  withStepTime,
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
  });

  it("keeps up to five distinct web links", () => {
    expect(
      parseLinks(
        "https://youtu.be/abc\nnot a link\nhttps://youtu.be/abc  https://tiktok.com/@a/video/1",
      ),
    ).toEqual(["https://youtu.be/abc", "https://tiktok.com/@a/video/1"]);
  });
  describe("step times", () => {
    const heat = "Heat the oil and simmer the tomatoes 10 minutes.";
    const crack = "Crack in the eggs, cover, cook 6 minutes.";
    const blank = () => ({ ...toForm(recipeFixture()), prep: "", cook: "", rest: "" });

    it("reads each step's time from the document and sends it back", () => {
      const previous = recipeFixture();
      const [first, second] = previous.step_sections[0]!.steps;
      Object.assign(first!, { minutes: 15, time_kind: "prep" });
      Object.assign(second!, { minutes: 6, time_kind: "cook" });
      const form = toForm(previous);
      expect(form.stepTimes).toEqual({
        [heat]: { minutes: 15, kind: "prep" },
        [crack]: { minutes: 6, kind: "cook" },
      });
      form.stepTimes[crack] = { minutes: 8, kind: "cook" };
      form.steps += "\nLet it rest.";
      form.stepTimes["Let it rest."] = { minutes: 30, kind: "rest" };
      const body = buildRecipeIn({ form, previous, parsed: [], detected: new Map() });
      const steps = body.step_sections?.flatMap((s) => s.steps ?? []) ?? [];
      expect(steps.map((s) => [s.minutes, s.time_kind])).toEqual([
        [15, "prep"],
        [8, "cook"],
        [null, null],
        [30, "rest"],
      ]);
    });

    it("rolls step times up into empty recipe times and keeps them in step", () => {
      let form = withStepTime(blank(), heat, { minutes: 15, kind: "prep" });
      form = withStepTime(form, `2. ${crack}`, { minutes: 6, kind: "cook" });
      expect([form.prep, form.cook, form.rest]).toEqual(["15", "6", ""]);
      form = withStepTime(form, heat, { minutes: 20, kind: "prep" });
      expect(form.prep).toBe("20");
      form = withStepTime(form, heat, { minutes: 20, kind: "rest" });
      expect([form.prep, form.rest]).toEqual(["", "20"]);
      form = withStepTime(form, heat, null);
      expect(form.rest).toBe("");
      expect(form.stepTimes).toEqual({ [crack]: { minutes: 6, kind: "cook" } });
    });

    it("leaves a recipe time the author set by hand", () => {
      const form = withStepTime({ ...blank(), cook: "45" }, crack, { minutes: 6, kind: "cook" });
      expect(form.cook).toBe("45");
    });

    it("takes a removed step's time out of the total", () => {
      const form = withStepTime(blank(), crack, { minutes: 6, kind: "cook" });
      const next = rollUpStepTimes(form, { ...form, steps: form.steps.replace(crack, "") });
      expect(next.cook).toBe("");
    });

    it("moves a step's time with it when the step is reworded", () => {
      const form = withStepTime(blank(), heat, { minutes: 15, kind: "prep" });
      const moved = renameStepTime(form, heat, "Heat the oil.");
      expect(moved.stepTimes).toEqual({ "Heat the oil.": { minutes: 15, kind: "prep" } });
      expect(renameStepTime(form, crack, "Crack.")).toBe(form);
    });
  });

  describe("step photos and videos", () => {
    const heat = "Heat the oil and simmer the tomatoes 10 minutes.";
    const crack = "Crack in the eggs, cover, cook 6 minutes.";
    const clip = {
      id: "0193f1a2-7b4c-7d8e-9f01-000000000001",
      kind: "video" as const,
      posterUrl: "/media/u/a/b/md.webp",
      videoUrl: "/media/u/a/b/video.mp4",
      durationMs: 24_000,
    };

    it("reads a step's video from the document, and sends set and removed media back", () => {
      const previous = recipeFixture();
      const first = previous.step_sections[0]!.steps[0]!;
      first.media = {
        media_id: clip.id,
        kind: "video",
        url: "/media/u/a/b/lg.webp",
        urls: { md: clip.posterUrl, lg: "/media/u/a/b/lg.webp" },
        video_url: clip.videoUrl,
        duration_ms: 24_000,
      };
      let form = toForm(previous);
      expect(form.stepMedia).toEqual({ [heat]: clip });

      const photo = { ...clip, id: "photo-1", kind: "image" as const, videoUrl: null };
      form = withStepMedia(form, heat, null);
      form = withStepMedia(form, `2. ${crack}`, photo);
      form = {
        ...form,
        steps: `${form.steps}
Serve.`,
      };
      form = withStepMedia(form, "Serve.", clip);
      const body = buildRecipeIn({ form, previous, parsed: [], detected: new Map() });
      const steps = body.step_sections?.flatMap((s) => s.steps ?? []) ?? [];
      expect(steps.map((s) => s.media_id)).toEqual([null, "photo-1", null, clip.id]);
    });

    it("moves a step's media with it when the step is reworded", () => {
      const form = withStepMedia(toForm(recipeFixture()), heat, clip);
      const moved = renameStepTime(form, heat, "Heat the oil.");
      expect(moved.stepMedia).toEqual({ "Heat the oil.": clip });
    });
  });
  it("keeps the author's ingredient choices and drops them when a line changes", () => {
    const tomato = {
      id: "cat-tomato",
      slug: "tomato",
      name: "tomato",
      name_plural: "tomatoes",
      category: "vegetables",
      image_url: "/v1/ingredients/images/tomato.svg",
      pending: false,
    };
    const previous = recipeFixture();
    const items = previous.ingredient_sections[0]!.items;
    items[1] = { ...items[1]!, ingredient: tomato, match_source: "author" };
    items[2] = { ...items[2]!, ingredient: { ...tomato, id: "cat-egg" }, match_source: "auto" };
    items[3] = { ...items[3]!, match_source: "none" };
    const form = toForm(previous);
    expect(form.ingredientLinks).toEqual({ "800 g tomatoes": tomato, parsley: null });

    const body = buildRecipeIn({
      form,
      previous,
      parsed: parsedFrom(["2 tbsp olive oil", "800 g tomatoes", "6 eggs", "fresh parsley"]),
      detected: new Map(),
    });
    const lines = body.ingredient_sections?.[0]?.items ?? [];
    expect(lines.map((l) => [l.ingredient_id ?? null, l.unlinked])).toEqual([
      [null, false],
      ["cat-tomato", false],
      [null, false],
      [null, false],
    ]);

    form.ingredientLinks = { ...form.ingredientLinks, "6 eggs": null };
    const again = buildRecipeIn({
      form,
      previous,
      parsed: parsedFrom(["6 eggs", "parsley"]),
      detected: new Map(),
    });
    expect(again.ingredient_sections?.[0]?.items?.map((l) => l.unlinked)).toEqual([true, true]);
  });
});
