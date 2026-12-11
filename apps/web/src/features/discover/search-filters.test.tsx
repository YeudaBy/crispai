import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

import { SearchFilters } from "./search-filters";

const push = vi.fn();
vi.mock("next/navigation", () => ({ useRouter: () => ({ push }) }));

const categories = [{ value: "soups", label: "מרקים" }];
const diets = [
  { value: "vegan", label: "טבעוני" },
  { value: "kosher_dairy", label: "כשר חלבי" },
];

function hidden(container: HTMLElement, name: string) {
  return [...container.querySelectorAll<HTMLInputElement>(`input[type="hidden"][name="${name}"]`)]
    .map((i) => i.value)
    .filter(Boolean);
}

function renderFilters() {
  return renderWithProviders(
    <form>
      <SearchFilters
        q="פסטה"
        initial={{ category: "soups", difficulty: "easy", maxMinutes: 30, diet: ["vegan"] }}
        categories={categories}
        diets={diets}
      />
    </form>,
  );
}

beforeEach(() => push.mockReset());

describe("SearchFilters", () => {
  it("shows diets as toggle chips that submit like checkboxes", async () => {
    const user = userEvent.setup();
    const { container } = renderFilters();
    expect(screen.queryByRole("checkbox")).not.toBeInTheDocument();
    const vegan = screen.getByRole("button", { name: "טבעוני" });
    const dairy = screen.getByRole("button", { name: "כשר חלבי" });
    expect(vegan).toHaveAttribute("aria-pressed", "true");
    expect(dairy).toHaveAttribute("aria-pressed", "false");

    await user.click(dairy);
    await user.click(vegan);
    expect(dairy).toHaveAttribute("aria-pressed", "true");
    expect(vegan).toHaveAttribute("aria-pressed", "false");
    expect(hidden(container, "diet")).toEqual(["kosher_dairy"]);
  });

  it("picks a category from the icon row and difficulty from the slider", async () => {
    const user = userEvent.setup();
    const { container } = renderFilters();
    expect(screen.getByRole("radio", { name: "מרקים" })).toBeChecked();
    await user.click(screen.getByRole("radio", { name: "כל הקטגוריות" }));
    expect(hidden(container, "category")).toEqual([]);

    const slider = screen.getByRole("slider", { name: "רמת קושי" });
    expect(slider).toHaveAttribute("aria-valuetext", "קל");
    slider.focus();
    await user.keyboard("{ArrowRight}");
    expect(hidden(container, "difficulty")).toEqual(["medium"]);
  });

  it("labels the time filter as prep time and has no sort filter", () => {
    renderFilters();
    expect(screen.getByRole("combobox", { name: "זמן הכנה" })).toBeInTheDocument();
    expect(screen.queryByRole("combobox", { name: "מיון" })).not.toBeInTheDocument();
  });

  it("clears every filter and reloads the results with only the search words", async () => {
    const user = userEvent.setup();
    const { container } = renderFilters();
    await user.click(screen.getByRole("button", { name: "ניקוי" }));

    expect(push).toHaveBeenCalledWith(`/search?${new URLSearchParams({ q: "פסטה" })}`);
    expect(hidden(container, "category")).toEqual([]);
    expect(hidden(container, "difficulty")).toEqual([]);
    expect(hidden(container, "max_minutes")).toEqual([]);
    expect(hidden(container, "diet")).toEqual([]);
    expect(screen.getByRole("button", { name: "טבעוני" })).toHaveAttribute("aria-pressed", "false");
    expect(screen.getByRole("radio", { name: "כל הקטגוריות" })).toBeChecked();
    expect(screen.getByRole("slider", { name: "רמת קושי" })).toHaveAttribute("aria-valuenow", "0");
  });
});
