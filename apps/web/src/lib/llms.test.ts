import { afterEach, describe, expect, it, vi } from "vitest";

import { GET } from "@/app/llms.txt/route";

import { llmsText } from "./llms";

afterEach(() => vi.unstubAllEnvs());

const recipe = (id: string, extra: Record<string, unknown> = {}) =>
  ({
    id,
    slug: `slug-${id}`,
    title: `Recipe ${id}`,
    description: null,
    cover: null,
    total_minutes: null,
    difficulty: null,
    status: "published",
    visibility: "public",
    author: { id: "u", handle: "dana", display_name: "Dana Levi", avatar_url: null },
    stats: {},
    published_at: "2026-12-01T00:00:00Z",
    updated_at: null,
    ...extra,
  }) as never;

describe("llms.txt", () => {
  it("follows the llmstxt.org layout: title, summary, then link sections", () => {
    const text = llmsText([], []);
    const lines = text.split("\n");
    expect(lines[0]).toBe("# CrispAI");
    expect(lines[2]?.startsWith("> ")).toBe(true);
    expect(text).toContain("## Browse");
    expect(text).toContain("- [All recipes](http://localhost:3000/recipes)");
    expect(text).toContain("http://localhost:3000/search?q={words}");
    expect(text).toContain("http://localhost:3000/r/{id}-{slug}");
    expect(text).toContain("http://localhost:3000/@{handle}");
    expect(text).toContain("## Optional");
    expect(text).not.toContain("## Newest recipes");
  });

  it("links browse pages under their kind", () => {
    const text = llmsText(
      [],
      [
        { kind: "category", name: "מאפים", path: "/recipes/baking" },
        { kind: "diet", name: "טבעוני", path: "/diets/vegan" },
      ],
    );
    expect(text).toContain(
      "## Recipes by category\n\n- [מאפים](http://localhost:3000/recipes/baking)",
    );
    expect(text).toContain("## Recipes by diet\n\n- [טבעוני](http://localhost:3000/diets/vegan)");
    expect(text).not.toContain("## Recipes by cuisine");
  });

  it("lists recipes with their author and a short description", () => {
    const text = llmsText(
      [
        recipe("1", { description: "A quick\nweeknight dish" }),
        recipe("2", { title: "Odd [name]" }),
      ],
      [],
    );
    expect(text).toContain(
      "- [Recipe 1](http://localhost:3000/r/1-slug-1): A quick weeknight dish (by Dana Levi)",
    );
    expect(text).toContain("- [Odd name](http://localhost:3000/r/2-slug-2): by Dana Levi");
  });

  it("is not served by a server that is hidden from search", async () => {
    vi.stubEnv("SEARCH_INDEXING", "off");
    const response = await GET();
    expect(response.status).toBe(404);
  });
});
