import { screen, within } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { renderWithProviders } from "@/test/render";

import { CategoryCircles, FeaturedRecipe, MoodLinks, RecipeRow } from "./home-blocks";
import type { RecipeSummary } from "./recipe-card";

function summary(overrides: Partial<RecipeSummary> = {}): RecipeSummary {
  return {
    id: "r1",
    slug: "shakshuka",
    title: "שקשוקה",
    description: "ביצים ברוטב עגבניות",
    cover: null,
    total_minutes: 90,
    difficulty: "easy",
    status: "published",
    visibility: "public",
    author: {
      id: "u1",
      handle: "dana",
      display_name: "דנה כהן",
      avatar_url: null,
      is_verified_creator: false,
    },
    stats: { likes: 0, saves: 0, cooked: 0, comments: 0, rating_avg: null, rating_count: 0 },
    published_at: "2026-12-01T10:00:00Z",
    updated_at: "2026-12-01T10:00:00Z",
    ...overrides,
  } as RecipeSummary;
}

describe("home blocks", () => {
  it("links every category, with an 'all' circle first", () => {
    renderWithProviders(
      <CategoryCircles
        label="קטגוריות"
        allLabel="הכל"
        categories={[{ id: "c1", slug: "baking", name: "אפייה" }]}
      />,
    );
    const nav = screen.getByRole("navigation", { name: "קטגוריות" });
    const links = within(nav).getAllByRole("link");
    expect(links.map((l) => l.textContent)).toEqual(["הכל", "אפייה"]);
    expect(links[0]).toHaveAttribute("href", "/search");
  });

  it("shows time and difficulty under each tile in the row", () => {
    renderWithProviders(<RecipeRow recipes={[summary()]} label="מהיר" />);
    expect(screen.getByRole("link", { name: "שקשוקה" })).toBeInTheDocument();
    expect(screen.getByText("שעה ו-30 דק׳ · קל")).toBeInTheDocument();
  });

  it("shows the featured recipe's author", () => {
    renderWithProviders(<FeaturedRecipe recipe={summary({ difficulty: null })} />);
    expect(screen.getByRole("heading", { name: "שקשוקה" })).toBeInTheDocument();
    expect(screen.getByText("דנה כהן")).toBeInTheDocument();
    expect(screen.getByText("· שעה ו-30 דק׳")).toBeInTheDocument();
  });

  it("links each mood to the search it stands for, like the app's home", () => {
    renderWithProviders(<MoodLinks label="מה מתחשק" />);
    const nav = screen.getByRole("navigation", { name: "מה מתחשק" });
    const links = within(nav).getAllByRole("link");
    expect(links.map((l) => [l.textContent, l.getAttribute("href")])).toEqual([
      ["חצי שעה וזהו", "/search?max_minutes=30"],
      ["קל להכנה", "/search?difficulty=easy"],
      ["צמחוני", "/search?diet=vegetarian"],
      ["בלי גלוטן", "/search?diet=gluten_free"],
    ]);
  });
});
