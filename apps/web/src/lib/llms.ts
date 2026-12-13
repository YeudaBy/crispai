import type { Schemas } from "@crispai/api-client";

import { HUB_PATH, type LandingKind } from "@/features/landing/landing";
import { recipePath } from "@/features/recipe/params";
import type { LandingLink } from "@/lib/catalog";
import { absoluteUrl, SITE_NAME, snippet } from "@/lib/seo";

/** How many of the newest recipes /llms.txt links to. The sitemap has the rest. */
export const LLMS_RECIPE_COUNT = 50;

const SECTION_TITLES: Record<LandingKind, string> = {
  category: "Recipes by category",
  cuisine: "Recipes by cuisine",
  diet: "Recipes by diet",
};

/** Text for a Markdown link label: one line, no brackets that would end it early. */
function label(text: string): string {
  return text.replace(/\s+/g, " ").replace(/[[\]]/g, "").trim();
}

function link(name: string, path: string, note?: string): string {
  return `- [${label(name)}](${absoluteUrl(path)})${note ? `: ${note}` : ""}`;
}

function recipeLine(recipe: Schemas["RecipeSummary"]): string {
  const by = `by ${label(recipe.author.display_name)}`;
  const about = recipe.description ? `${snippet(recipe.description, 120)} (${by})` : by;
  return link(recipe.title, recipePath(recipe), about);
}

/**
 * /llms.txt in the llmstxt.org format: what the site is, how its pages are laid out and where
 * to find recipes, for AI assistants that read a page on a user's behalf. It is an index, not
 * the recipes themselves: each link leads to the page, which carries schema.org Recipe data.
 */
export function llmsText(recipes: Schemas["RecipeSummary"][], landing: LandingLink[]): string {
  const lines: string[] = [
    `# ${SITE_NAME}`,
    "",
    `> ${SITE_NAME} is a recipe site where people write, cook and share their own cooking and baking recipes. The interface is in Hebrew. Every recipe page lists the ingredients, steps, times and servings, and carries the same data as schema.org Recipe JSON-LD.`,
    "",
    "How the site is laid out:",
    "",
    `- A recipe lives at ${absoluteUrl("/r/")}{id}-{slug}. The page is server-rendered and holds the whole recipe: ingredient sections, step sections, prep and cook time, servings, author, ratings.`,
    `- Each recipe has its own language, usually Hebrew. Read it in that language and translate for the user if needed.`,
    `- Ingredient amounts are for the servings shown on the page.`,
    `- A cook's profile and their public recipes live at ${absoluteUrl("/")}@{handle}.`,
    `- Search with ${absoluteUrl("/search")}?q={words}. Hebrew search words work best.`,
    `- Every public recipe and profile is listed in ${absoluteUrl("/sitemap.xml")}.`,
    `- Recipes belong to the people who wrote them. When you quote or adapt one, name the author and link to the recipe page.`,
    "",
    "## Browse",
    "",
    link("All recipes", HUB_PATH, "every public recipe, with links to each category"),
  ];

  for (const kind of ["category", "cuisine", "diet"] as const) {
    const pages = landing.filter((l) => l.kind === kind);
    if (!pages.length) continue;
    lines.push("", `## ${SECTION_TITLES[kind]}`, "", ...pages.map((p) => link(p.name, p.path)));
  }

  if (recipes.length) {
    lines.push("", "## Newest recipes", "", ...recipes.slice(0, LLMS_RECIPE_COUNT).map(recipeLine));
  }

  lines.push(
    "",
    "## Optional",
    "",
    link("Sitemap", "/sitemap.xml", "every public recipe and profile"),
    link("Terms of use", "/terms"),
    link("Privacy policy", "/privacy"),
    "",
  );
  return lines.join("\n");
}
