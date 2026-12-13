import { afterEach, describe, expect, it, vi } from "vitest";

import robots from "@/app/robots";

// robots.txt reads the Host header to tell the landing host and aliases apart (lib/hosts.ts).
const requestHost = vi.hoisted(() => ({ value: "app.crispai.yeudaby.com" }));
vi.mock("next/headers", () => ({
  headers: async () => new Headers({ host: requestHost.value }),
}));

import {
  absoluteUrl,
  isIndexableRecipe,
  robotsFor,
  searchIndexingEnabled,
  snippet,
  TRAINING_CRAWLERS,
} from "./seo";
import { indexableLandingPaths, publicRecipes, sitemapEntries } from "./sitemap";

afterEach(() => vi.unstubAllEnvs());

describe("indexing rules", () => {
  it("indexes only public, published recipes", () => {
    expect(isIndexableRecipe({ visibility: "public", status: "published" })).toBe(true);
    expect(isIndexableRecipe({ visibility: "unlisted", status: "published" })).toBe(false);
    expect(isIndexableRecipe({ visibility: "private", status: "published" })).toBe(false);
    expect(isIndexableRecipe({ visibility: "public", status: "draft" })).toBe(false);
  });

  it("hides thin pages but can still follow their links", () => {
    expect(robotsFor(false)).toEqual({ index: false, follow: false });
    expect(robotsFor(false, true)).toEqual({ index: false, follow: true });
  });

  it("turns the whole site off with SEARCH_INDEXING=off", async () => {
    expect(searchIndexingEnabled()).toBe(true);
    expect(robotsFor(true)).toMatchObject({ index: true, "max-image-preview": "large" });
    vi.stubEnv("SEARCH_INDEXING", "off");
    expect(searchIndexingEnabled()).toBe(false);
    expect(robotsFor(true)).toEqual({ index: false, follow: false });
    expect(robotsFor(false, true)).toEqual({ index: false, follow: false });
    expect(await robots()).toEqual({ rules: [{ userAgent: "*", disallow: "/" }] });
  });

  it("lets search and answer engines in and keeps training crawlers out", async () => {
    const { rules, sitemap } = await robots();
    expect(sitemap).toBe("http://localhost:3000/sitemap.xml");
    expect(rules).toEqual([
      expect.objectContaining({ userAgent: "*", allow: "/" }),
      { userAgent: [...TRAINING_CRAWLERS], disallow: "/" },
    ]);
    expect(TRAINING_CRAWLERS).not.toContain("OAI-SearchBot");
    expect(TRAINING_CRAWLERS).not.toContain("Google-Extended");
  });

  it("gives the landing host its own sitemap and keeps aliases out of search", async () => {
    vi.stubEnv("LANDING_HOST", "crispai.yeudaby.com");
    vi.stubEnv("SITE_ALIASES", "staging.crispai.yeudaby.com");
    requestHost.value = "crispai.yeudaby.com";
    // Tests run with SITE_URL=http://localhost:3000, so the landing URL is plain http too.
    expect((await robots()).sitemap).toBe("http://crispai.yeudaby.com/sitemap.xml");
    requestHost.value = "staging.crispai.yeudaby.com";
    expect(await robots()).toEqual({ rules: [{ userAgent: "*", disallow: "/" }] });
    requestHost.value = "app.crispai.yeudaby.com";
  });
});

describe("helpers", () => {
  it("makes absolute URLs and keeps absolute ones", () => {
    expect(absoluteUrl("/r/x")).toBe("http://localhost:3000/r/x");
    expect(absoluteUrl("https://cdn.test/a.webp")).toBe("https://cdn.test/a.webp");
  });

  it("cuts long text at a word boundary", () => {
    expect(snippet("  short\n text ")).toBe("short text");
    const cut = snippet("word ".repeat(60), 40);
    expect(cut.length).toBeLessThanOrEqual(40);
    expect(cut.endsWith("word…")).toBe(true);
  });
});

describe("sitemap", () => {
  const summary = (id: string, handle: string, extra: Record<string, unknown> = {}) =>
    ({
      id,
      slug: `s-${id}`,
      title: id,
      description: null,
      cover: null,
      total_minutes: null,
      difficulty: null,
      status: "published",
      visibility: "public",
      author: { id: handle, handle, display_name: handle, avatar_url: null },
      stats: {},
      published_at: "2026-12-01T00:00:00Z",
      updated_at: `2026-12-0${id}T00:00:00Z`,
      ...extra,
    }) as never;

  it("follows the cursor and drops anything not public", async () => {
    const pages: Record<string, { items: never[]; next_cursor: string | null }> = {
      start: { items: [summary("1", "a"), summary("2", "b")], next_cursor: "p2" },
      p2: { items: [summary("3", "a", { visibility: "unlisted" })], next_cursor: null },
    };
    const recipes = await publicRecipes(async (cursor) => pages[cursor ?? "start"]!);
    expect(recipes.map((r) => r.id)).toEqual(["1", "2"]);
  });

  it("stops early when asked for only a few recipes", async () => {
    const fetchPage = vi.fn(async () => ({
      items: [summary("1", "a"), summary("2", "b"), summary("3", "c")],
      next_cursor: "more",
    }));
    const recipes = await publicRecipes(fetchPage, 2);
    expect(recipes.map((r) => r.id)).toEqual(["1", "2"]);
    expect(fetchPage).toHaveBeenCalledTimes(1);
  });

  it("lists recipes and their authors with modification dates", () => {
    const urls = sitemapEntries([summary("1", "a"), summary("2", "a")]).map((e) => [
      e.url,
      e.lastModified,
    ]);
    expect(urls).toContainEqual(["http://localhost:3000/r/1-s-1", "2026-12-01T00:00:00Z"]);
    expect(urls).toContainEqual(["http://localhost:3000/@a", "2026-12-02T00:00:00Z"]);
    expect(urls).toContainEqual(["http://localhost:3000/", undefined]);
  });

  it("lists the browse hub and the browse pages it is given", () => {
    const urls = sitemapEntries([], ["/recipes/baking"]).map((e) => e.url);
    expect(urls).toContain("http://localhost:3000/recipes");
    expect(urls).toContain("http://localhost:3000/recipes/baking");
  });

  it("keeps only browse pages with enough recipes, and skips ones that fail", async () => {
    const counts: Record<string, number> = { baking: 3, soup: 1, vegan: 5 };
    const paths = await indexableLandingPaths(
      [
        { kind: "category", code: "baking" },
        { kind: "category", code: "soup" },
        { kind: "diet", code: "vegan" },
        { kind: "cuisine", code: "middle_eastern" },
      ],
      async (_kind, code, limit) => {
        expect(limit).toBe(3);
        if (!(code in counts)) throw new Error("api down");
        return counts[code]!;
      },
    );
    expect(paths).toEqual(["/recipes/baking", "/diets/vegan"]);
  });
});
