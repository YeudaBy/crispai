import { act, fireEvent, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";

import { renderWithProviders } from "@/test/render";

import type { SwipeCard } from "./model";
import { SwipeDeck } from "./swipe-deck";

const put = vi.fn();
const del = vi.fn();
const get = vi.fn();
const push = vi.fn();
vi.mock("@/lib/api/browser", () => ({
  browserApi: {
    PUT: (...a: unknown[]) => put(...a),
    DELETE: (...a: unknown[]) => del(...a),
    GET: (...a: unknown[]) => get(...a),
  },
}));
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push }),
  usePathname: () => "/swipe",
}));

const ok = (data: unknown) => ({ data, response: new Response(null) });

function card(id: string, title: string): SwipeCard {
  return {
    recipe: {
      id,
      slug: title.toLowerCase(),
      title,
      description: null,
      cover: null,
      total_minutes: 30,
      difficulty: "easy",
      status: "published",
      visibility: "public",
      author: {
        id: "u1",
        handle: "noa",
        display_name: "Noa",
        avatar_url: null,
        is_verified_creator: false,
      },
      stats: {
        likes: 0,
        saves: 0,
        cooked: 0,
        comments: 0,
        forks: 0,
        rating_avg: null,
        rating_count: 0,
      },
      published_at: null,
      updated_at: "2026-12-16T00:00:00Z",
    },
    category: "soup",
    ingredients: ["2 carrots", "1 onion"],
    ingredient_count: 8,
    step_count: 4,
    dietary_flags: ["vegan"],
  } as SwipeCard;
}

const deck = [card("a", "Soup"), card("b", "Salad"), card("c", "Cake")];

function renderDeck(signedIn = true, initial = deck) {
  return renderWithProviders(
    <SwipeDeck
      initial={initial}
      query={{}}
      signedIn={signedIn}
      filtered={false}
      dietNames={{ vegan: "טבעוני" }}
    />,
  );
}

function topTitle() {
  return screen.getAllByRole("heading", { level: 3 }).at(-1)?.textContent;
}

beforeEach(() => {
  vi.useFakeTimers({ shouldAdvanceTime: true });
  put.mockReset().mockResolvedValue(ok({ saved: true }));
  del.mockReset().mockResolvedValue(ok(null));
  get.mockReset().mockResolvedValue(ok({ items: [] }));
  push.mockReset();
  window.localStorage.clear();
  Object.defineProperty(navigator, "vibrate", { value: vi.fn(), configurable: true });
});

afterEach(() => {
  vi.useRealTimers();
});

async function settle() {
  await act(async () => {
    vi.advanceTimersByTime(300);
  });
}

it("saves with the heart button, sends it and lists it as saved", async () => {
  renderDeck();
  expect(topTitle()).toBe("Soup");

  await userEvent.click(screen.getByRole("button", { name: "לשמור" }));
  await settle();

  expect(put).toHaveBeenCalledWith("/v1/swipe/decisions/{recipe_id}", {
    params: { path: { recipe_id: "a" } },
    body: { action: "save" },
  });
  expect(topTitle()).toBe("Salad");
  expect(screen.getByRole("link", { name: "Soup" })).toHaveAttribute("href", "/r/a-soup");
});

it("skips with the left arrow and undoes with Z", async () => {
  renderDeck();
  fireEvent.keyDown(window, { key: "ArrowLeft" });
  await settle();
  expect(put).toHaveBeenCalledWith(
    "/v1/swipe/decisions/{recipe_id}",
    expect.objectContaining({ body: { action: "skip" } }),
  );
  expect(topTitle()).toBe("Salad");

  fireEvent.keyDown(window, { key: "z" });
  expect(del).toHaveBeenCalledWith("/v1/swipe/decisions/{recipe_id}", {
    params: { path: { recipe_id: "a" } },
  });
  expect(topTitle()).toBe("Soup");
});

it("flips to the ingredients and opens the recipe", async () => {
  renderDeck();
  await userEvent.click(screen.getByRole("button", { name: "מה צריך" }));
  expect(screen.getByText("2 carrots")).toBeInTheDocument();
  expect(screen.getByText("ועוד 6 מצרכים")).toBeInTheDocument();
  expect(screen.getByText("טבעוני")).toBeInTheDocument();

  fireEvent.keyDown(window, { key: "ArrowUp" });
  expect(push).toHaveBeenCalledWith("/r/a-soup");
});

it("asks a guest to sign in before saving, and lets them skip freely", async () => {
  renderDeck(false);
  await userEvent.click(screen.getByRole("button", { name: "לשמור" }));
  expect(screen.getByRole("dialog", { name: "רוצים לשמור את המתכון?" })).toBeInTheDocument();
  expect(put).not.toHaveBeenCalled();

  await userEvent.click(screen.getByRole("button", { name: "לא עכשיו" }));
  await userEvent.click(screen.getByRole("button", { name: "לדלג" }));
  await settle();
  expect(put).not.toHaveBeenCalled();
  expect(topTitle()).toBe("Salad");
});

it("asks for more cards with the seen ones left out, then says when it is done", async () => {
  const full = Array.from({ length: 20 }, (_, i) => card(`r${i}`, `Recipe ${i}`));
  renderDeck(true, full);
  for (let i = 0; i < 15; i++) {
    fireEvent.keyDown(window, { key: "ArrowLeft" });
    await settle();
  }
  expect(get).toHaveBeenCalledTimes(1);
  expect(get).toHaveBeenCalledWith("/v1/swipe/deck", {
    params: { query: { limit: 20, exclude: full.map((c) => c.recipe.id) } },
  });

  for (let i = 0; i < 5; i++) {
    fireEvent.keyDown(window, { key: "ArrowLeft" });
    await settle();
  }
  expect(await screen.findByText("עברתם על הכל")).toBeInTheDocument();
});

it("tells the person when a save fails", async () => {
  put.mockResolvedValue({ error: { detail: "x" }, response: new Response(null, { status: 500 }) });
  renderDeck();
  await userEvent.click(screen.getByRole("button", { name: "לשמור" }));
  await settle();
  expect(navigator.vibrate).toHaveBeenLastCalledWith([30, 50, 30]);
});
