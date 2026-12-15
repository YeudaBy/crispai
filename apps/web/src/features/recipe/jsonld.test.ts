import { describe, expect, it } from "vitest";

import { recipeFixture } from "@/test/fixtures";

import {
  profileJsonLd,
  recipeBreadcrumbJsonLd,
  recipeImages,
  recipeJsonLd,
  siteJsonLd,
} from "./jsonld";

const URL = "http://localhost:3000/r/x-shakshuka";
const media = (url: string) => ({
  media_id: url,
  kind: "image" as const,
  url,
  blurhash: null,
  width: 1600,
  height: 1067,
  alt: null,
});

describe("recipe JSON-LD for Google and AI answers", () => {
  it("lists the cover crops Google asks for, then the cover and gallery, as absolute URLs", () => {
    const doc = recipeFixture({
      cover: media("/media/cover.webp"),
      gallery: [media("https://cdn.test/a.webp"), media("/media/cover.webp")],
    });
    const base = "http://localhost:3000/r/01a22dbe-ae09-7489-a4d7-ed12fba14604-shakshuka/images";
    expect(recipeImages(doc)).toEqual([
      `${base}/16x9.jpg?v=3`,
      `${base}/4x3.jpg?v=3`,
      `${base}/1x1.jpg?v=3`,
      "http://localhost:3000/media/cover.webp",
      "https://cdn.test/a.webp",
    ]);
  });

  it("lists the cover alone for a private recipe, which has no crops", () => {
    const doc = recipeFixture({ cover: media("/media/cover.webp"), visibility: "private" });
    expect(recipeImages(doc)).toEqual(["http://localhost:3000/media/cover.webp"]);
  });

  it("falls back to the last step photo when there is no cover", () => {
    const doc = recipeFixture();
    doc.step_sections[1]!.steps[0]!.media = media("/media/plated.webp");
    expect(recipeJsonLd(doc, URL).image).toEqual(["http://localhost:3000/media/plated.webp"]);
  });

  it("leaves image out rather than inventing one", () => {
    expect(recipeJsonLd(recipeFixture(), URL)).not.toHaveProperty("image");
  });

  it("links the author, publisher and dates", () => {
    const ld = recipeJsonLd(recipeFixture(), URL);
    expect(ld).toMatchObject({
      "@id": `${URL}#recipe`,
      author: { "@type": "Person", name: "Noa Cohen", url: "http://localhost:3000/@noa_cooks" },
      publisher: { "@id": "http://localhost:3000/#organization" },
      datePublished: "2026-11-30T10:00:00Z",
      dateModified: "2026-11-30T10:00:00Z",
      suitableForDiet: ["https://schema.org/VegetarianDiet"],
      tool: [{ "@type": "HowToTool", name: "Skillet" }],
    });
  });

  it("uses plain steps unless every section has a name", () => {
    const flat = recipeJsonLd(recipeFixture(), URL).recipeInstructions as { "@type": string }[];
    expect(flat.map((s) => s["@type"])).toEqual(["HowToStep", "HowToStep", "HowToStep"]);

    const doc = recipeFixture();
    doc.step_sections[0]!.title = "Sauce";
    const sections = recipeJsonLd(doc, URL).recipeInstructions as {
      "@type": string;
      name: string;
      itemListElement: unknown[];
    }[];
    expect(sections.map((s) => [s["@type"], s.name, s.itemListElement.length])).toEqual([
      ["HowToSection", "Sauce", 2],
      ["HowToSection", "To serve", 1],
    ]);
  });

  it("credits the original of a fork or an adapted source", () => {
    expect(recipeJsonLd(recipeFixture({ forked_from_id: "abc" }), URL).isBasedOn).toBe(
      "http://localhost:3000/r/abc",
    );
    const adapted = recipeFixture({
      source: { type: "url", url: "https://example.com/r", name: "Example" },
    });
    expect(recipeJsonLd(adapted, URL).isBasedOn).toBe("https://example.com/r");
  });

  it("adds a rating only when readers rated it", () => {
    const base = recipeFixture();
    const rated = recipeFixture({
      stats: { ...base.stats, rating_avg: "4.50", rating_count: 8, comments: 2 },
    });
    expect(recipeJsonLd(rated, URL)).toMatchObject({
      aggregateRating: { ratingValue: 4.5, ratingCount: 8, bestRating: 5, worstRating: 1 },
      commentCount: 2,
    });
  });

  it("places the recipe under its first category in breadcrumbs", () => {
    const crumbs = recipeBreadcrumbJsonLd(recipeFixture(), "Crispi").itemListElement as {
      name: string;
      item: string;
    }[];
    expect(crumbs.map((c) => c.name)).toEqual(["Crispi", "Breakfast", "Shakshuka"]);
    expect(crumbs[1]?.item).toBe("http://localhost:3000/recipes/breakfast");
  });

  it("falls back to the author when the recipe has no category", () => {
    const crumbs = recipeBreadcrumbJsonLd(recipeFixture({ categories: [] }), "Crispi")
      .itemListElement as { name: string }[];
    expect(crumbs.map((c) => c.name)).toEqual(["Crispi", "Noa Cohen", "Shakshuka"]);
  });
});

describe("profile and site JSON-LD", () => {
  it("describes a creator page", () => {
    const ld = profileJsonLd({
      id: "u1",
      handle: "noa_cooks",
      display_name: "Noa Cohen",
      avatar_url: null,
      default_avatar: "pot",
      is_verified_creator: false,
      bio: "Home cook",
      links: [{ label: "instagram", url: "https://instagram.com/noa" }],
      recipe_count: 3,
      follower_count: 10,
      activity_visibility: "followers" as const,
      following_count: 1,
      created_at: "2026-11-01T00:00:00Z",
    });
    expect(ld).toMatchObject({
      "@type": "ProfilePage",
      mainEntity: {
        "@type": "Person",
        name: "Noa Cohen",
        alternateName: "@noa_cooks",
        description: "Home cook",
        sameAs: ["https://instagram.com/noa"],
      },
    });
    expect(ld.mainEntity).not.toHaveProperty("image");
  });

  it("names the site and its publisher", () => {
    const graph = siteJsonLd("Recipes")["@graph"] as { "@type": string }[];
    expect(graph.map((n) => n["@type"])).toEqual(["WebSite", "Organization"]);
  });

  it("tells agents how to search the site", () => {
    const [site] = siteJsonLd("Recipes")["@graph"] as Record<string, unknown>[];
    expect(site?.potentialAction).toEqual({
      "@type": "SearchAction",
      target: {
        "@type": "EntryPoint",
        urlTemplate: "http://localhost:3000/search?q={search_term_string}",
      },
      "query-input": "required name=search_term_string",
    });
  });
});
