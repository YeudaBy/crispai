import { fireEvent, screen } from "@testing-library/react";

import { recipeFixture } from "@/test/fixtures";
import { renderWithProviders } from "@/test/render";

import { ShoppingList } from "./shopping-list";

const get = vi.fn();
const patch = vi.fn();
vi.mock("@/lib/api/browser", () => ({
  browserApi: {
    GET: (...a: unknown[]) => get(...a),
    PATCH: (...a: unknown[]) => patch(...a),
    POST: vi.fn(),
    DELETE: vi.fn(),
  },
}));

const item = (over: Record<string, unknown>) => ({
  id: "i1",
  text: "2 כוסות קמח",
  recipe_id: null,
  recipe_title: null,
  checked: false,
  created_at: "2026-12-10T10:00:00Z",
  ...over,
});

beforeEach(() => {
  get.mockReset();
  patch.mockReset().mockResolvedValue({ data: {}, response: new Response(null) });
});

it("shows which recipe an item came from, with a link", async () => {
  const recipe = recipeFixture();
  get.mockResolvedValue({ data: recipe, response: new Response(null) });
  renderWithProviders(
    <ShoppingList
      initial={[item({ recipe_id: recipe.id, recipe_title: recipe.title })] as never}
    />,
  );

  fireEvent.click(screen.getByRole("button", { name: "מאיזה מתכון הגיע 2 כוסות קמח" }));

  expect(await screen.findByText("מהמתכון")).toBeInTheDocument();
  expect(document.querySelector("[data-slot='popover-scrim']")).toBeInTheDocument(); // page dims
  expect(screen.getByText("נוסף לרשימה 10 בדצמבר")).toBeInTheDocument();
  expect(screen.getByRole("link", { name: "למתכון" })).toHaveAttribute(
    "href",
    `/r/${recipe.id}-${recipe.slug}`,
  );
  expect(get).toHaveBeenCalledTimes(1);
});

it("still ticks an item from a recipe with its own checkbox", () => {
  renderWithProviders(
    <ShoppingList initial={[item({ recipe_id: "r1", recipe_title: "עוגה" })] as never} />,
  );
  const box = screen.getByRole("checkbox", { name: "2 כוסות קמח" });
  fireEvent.click(box);
  expect(box).toHaveAttribute("aria-checked", "true");
  expect(get).not.toHaveBeenCalled();
});

it("ticks a hand-written item by its name", () => {
  renderWithProviders(<ShoppingList initial={[item({})] as never} />);
  fireEvent.click(screen.getByText("2 כוסות קמח"));
  expect(screen.getByRole("checkbox")).toHaveAttribute("aria-checked", "true");
});

it("keeps one list, without a heading per recipe, unticked items first", () => {
  renderWithProviders(
    <ShoppingList
      initial={
        [
          item({ id: "a", text: "קמח", recipe_id: "r1", recipe_title: "עוגה", checked: true }),
          item({ id: "b", text: "ביצה", recipe_id: "r2", recipe_title: "חלה" }),
          item({ id: "c", text: "חלב" }),
        ] as never
      }
    />,
  );
  expect(screen.queryByRole("heading")).not.toBeInTheDocument();
  expect(screen.getAllByRole("listitem").map((li) => li.textContent)).toEqual([
    "ביצה",
    "חלב",
    "קמח",
  ]);
});
