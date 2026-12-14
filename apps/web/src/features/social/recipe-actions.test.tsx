import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";

import { recipeFixture } from "@/test/fixtures";
import { renderWithProviders } from "@/test/render";

import { RecipeActions } from "./recipe-actions";

const post = vi.fn();
vi.mock("@/lib/api/browser", () => ({
  browserApi: { POST: (...a: unknown[]) => post(...a), DELETE: vi.fn(), GET: vi.fn() },
}));
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn() }),
  usePathname: () => "/",
}));

const ok = (data: unknown) => ({ data, response: new Response(null) });

beforeEach(() => {
  post.mockReset();
  Object.defineProperty(navigator, "vibrate", { value: vi.fn(), configurable: true });
});

it("gives readers like, save and a menu as a row of tiles", async () => {
  const recipe = recipeFixture();
  renderWithProviders(<RecipeActions recipe={recipe} signedIn />);

  expect(screen.getByRole("button", { name: /שמירה/ })).toHaveAttribute("aria-pressed", "false");
  expect(screen.getByRole("button", { name: "לייק" })).toBeInTheDocument();
  expect(screen.queryByRole("link", { name: /עריכה/ })).not.toBeInTheDocument();

  await userEvent.click(screen.getByRole("button", { name: "עוד פעולות" }));
  const items = screen.getAllByRole("menuitem").map((item) => item.textContent?.trim());
  expect(items).toEqual([
    "שמירה לאוסף",
    expect.stringContaining("גרסה משלי"),
    "שיתוף",
    "הדפסה",
    "דיווח",
  ]);
});

it("gives the author an edit tile and no report", async () => {
  const recipe = recipeFixture({
    viewer: {
      can_edit: true,
      liked: false,
      saved: false,
      rating: null,
      reactions: { counts: [] },
    },
  });
  renderWithProviders(<RecipeActions recipe={recipe} signedIn />);

  expect(screen.getByRole("link", { name: /עריכה/ })).toHaveAttribute(
    "href",
    `/r/${recipe.id}/edit`,
  );
  await userEvent.click(screen.getByRole("button", { name: "עוד פעולות" }));
  expect(screen.queryByRole("menuitem", { name: "דיווח" })).not.toBeInTheDocument();
});

it("likes with a pop and a vibration, and updates the count", async () => {
  post.mockResolvedValue(ok({ liked: true, like_count: 8 }));
  renderWithProviders(<RecipeActions recipe={recipeFixture()} signedIn />);

  await userEvent.click(screen.getByRole("button", { name: "לייק" }));

  const button = await screen.findByRole("button", { name: "אהבתי" });
  expect(button).toHaveAttribute("aria-pressed", "true");
  expect(button).toHaveAttribute("data-pop");
  expect(button).toHaveTextContent("8");
  expect(navigator.vibrate).toHaveBeenCalled();
});
