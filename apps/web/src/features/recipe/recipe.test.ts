import { describe, expect, it } from "vitest";

import { recipeFixture } from "@/test/fixtures";

import { cleanNumber, humanDuration, isoDuration } from "./format";
import { recipeJsonLd, serializeJsonLd } from "./jsonld";
import { parseRecipeParam, recipePath } from "./params";

describe("recipe URL params", () => {
  it("parses id and slug, and tolerates a bare id", () => {
    const id = "01a22dbe-ae09-7489-a4d7-ed12fba14604";
    expect(parseRecipeParam(`${id}-shakshuka`)).toEqual({ id, slug: "shakshuka" });
    expect(parseRecipeParam(id)).toEqual({ id, slug: null });
    expect(parseRecipeParam(id.toUpperCase())?.id).toBe(id);
    expect(parseRecipeParam("not-a-recipe")).toBeNull();
    expect(recipePath({ id, slug: "shakshuka" })).toBe(`/r/${id}-shakshuka`);
  });
});

describe("formatting", () => {
  it.each([
    [0, "PT0M"],
    [10, "PT10M"],
    [60, "PT1H"],
    [95, "PT1H35M"],
  ])("isoDuration(%i) = %s", (minutes, iso) => expect(isoDuration(minutes)).toBe(iso));

  it("isoDuration is undefined for missing values", () => {
    expect(isoDuration(null)).toBeUndefined();
  });

  it("humanDuration is localized", () => {
    expect(humanDuration(30, "en")).toBe("30 sec");
    expect(humanDuration(1500, "en")).toBe("25 min");
    expect(humanDuration(5400, "en")).toBe("1 hr 30 min");
    expect(humanDuration(7200, "en")).toBe("2 hr");
  });

  it("cleanNumber drops API decimal padding", () => {
    expect(cleanNumber("4.000")).toBe("4");
    expect(cleanNumber("1.500")).toBe("1.5");
    expect(cleanNumber("abc")).toBe("abc");
  });
});

describe("JSON-LD", () => {
  it("describes the recipe for search engines", () => {
    const ld = recipeJsonLd(recipeFixture(), "https://crispai.test/en/r/x");
    expect(ld).toMatchObject({
      "@type": "Recipe",
      name: "Shakshuka",
      prepTime: "PT10M",
      cookTime: "PT1H25M",
      totalTime: "PT1H35M",
      recipeYield: ["4", "4 servings"],
      recipeCuisine: "Israeli",
      recipeIngredient: ["2 tbsp olive oil", "800 g tomatoes", "6 eggs", "parsley"],
    });
    expect((ld.recipeInstructions as unknown[]).length).toBe(3);
    expect(ld).not.toHaveProperty("aggregateRating");
  });

  it("cannot break out of the script tag", () => {
    const json = serializeJsonLd({ name: "</script><script>alert(1)</script>" });
    expect(json).not.toContain("</script>");
    expect(JSON.parse(json).name).toBe("</script><script>alert(1)</script>");
  });
});
