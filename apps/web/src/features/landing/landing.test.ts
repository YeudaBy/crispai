import { describe, expect, it } from "vitest";

import { codeForSlug, landingJsonLd, landingPath, landingQuery, toUrlSlug } from "./landing";

describe("browse page URLs", () => {
  it("uses hyphens in URLs and maps them back to taxonomy codes", () => {
    expect(toUrlSlug("gluten_free")).toBe("gluten-free");
    expect(landingPath("category", "baking")).toBe("/recipes/baking");
    expect(landingPath("cuisine", "middle_eastern")).toBe("/cuisines/middle-eastern");
    expect(landingPath("diet", "gluten_free")).toBe("/diets/gluten-free");
    expect(codeForSlug("Gluten-Free", ["vegan", "gluten_free"])).toBe("gluten_free");
    expect(codeForSlug("nope", ["vegan"])).toBeNull();
  });

  it("filters search by the right field", () => {
    expect(landingQuery("category", "baking")).toEqual({ category: "baking", sort: "popular" });
    expect(landingQuery("cuisine", "italian")).toEqual({ cuisine: "italian", sort: "popular" });
    expect(landingQuery("diet", "vegan")).toEqual({ diet: ["vegan"], sort: "popular" });
  });
});

describe("browse page JSON-LD", () => {
  it("lists the recipes and places the page under the hub", () => {
    const [page, crumbs] = landingJsonLd({
      name: "מאפים",
      description: "d",
      path: "/recipes/baking",
      recipes: [{ id: "a", slug: "bread" }] as never,
      homeName: "CrispAI",
      hubName: "מתכונים",
    });
    expect(page).toMatchObject({
      "@type": "CollectionPage",
      url: "http://localhost:3000/recipes/baking",
      mainEntity: {
        itemListElement: [
          { "@type": "ListItem", position: 1, url: "http://localhost:3000/r/a-bread" },
        ],
      },
    });
    expect((crumbs?.itemListElement as { name: string }[]).map((c) => c.name)).toEqual([
      "CrispAI",
      "מתכונים",
      "מאפים",
    ]);
  });

  it("has no item list when the page is empty, and the hub has two crumbs", () => {
    const [page, crumbs] = landingJsonLd({
      name: "hub",
      description: "d",
      path: "/recipes",
      recipes: [],
      homeName: "CrispAI",
      hubName: "מתכונים",
    });
    expect(page).not.toHaveProperty("mainEntity");
    expect(crumbs?.itemListElement).toHaveLength(2);
  });
});
