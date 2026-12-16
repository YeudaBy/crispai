import { screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";

import { renderWithProviders } from "@/test/render";

import { Cooked } from "./cooked";

const get = vi.fn();
vi.mock("@/lib/api/browser", () => ({
  browserApi: { GET: (...a: unknown[]) => get(...a), POST: vi.fn(), DELETE: vi.fn() },
}));
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
  usePathname: () => "/r/x",
}));

const user = (id: string, name: string) => ({
  id,
  handle: name,
  display_name: name,
  avatar_url: null,
  default_avatar: "whisk",
});
const post = (id: string, by: ReturnType<typeof user>) => ({
  id,
  recipe_id: "r1",
  user: by,
  note: `note ${id}`,
  photo: null,
  photos: [] as { media_id: string; url: string; width: number; height: number }[],
  stars: null as number | null,
  created_at: "2026-12-10T10:00:00Z",
});

it("lets the author delete their post and others report it", async () => {
  get.mockResolvedValue({
    data: { items: [post("p1", user("me", "dana")), post("p2", user("u2", "noa"))] },
    response: new Response(null),
  });
  renderWithProviders(<Cooked recipeId="r1" signedIn viewerId="me" />);
  const [mine, theirs] = await screen.findAllByRole("listitem");
  expect(within(mine!).getByRole("button", { name: "מחיקה" })).toBeVisible();
  expect(within(mine!).queryByRole("button", { name: /דיווח/ })).toBeNull();

  await userEvent.setup().click(within(theirs!).getByRole("button", { name: /דיווח/ }));
  expect(await screen.findByRole("dialog")).toBeVisible();
});

it("shows every photo and the stars on a post", async () => {
  const photo = (n: number) => ({
    media_id: `m${n}`,
    url: `https://cdn.test/${n}.jpg`,
    width: 800,
    height: 800,
  });
  get.mockResolvedValue({
    data: {
      items: [{ ...post("p1", user("u2", "noa")), photos: [1, 2, 3].map(photo), stars: 4 }],
    },
    response: new Response(null),
  });
  renderWithProviders(<Cooked recipeId="r1" signedIn viewerId="me" />);
  const item = await screen.findByRole("listitem");
  expect(item.querySelectorAll("img")).toHaveLength(3);
  expect(within(item).getByLabelText("4 מתוך 5 כוכבים")).toBeVisible();
});

it("sends people who can rate to the rate card, and lets the author share here", async () => {
  get.mockResolvedValue({ data: { items: [] }, response: new Response(null) });
  const { unmount } = renderWithProviders(<Cooked recipeId="r1" signedIn viewerId="me" />);
  expect(await screen.findByRole("link", { name: /בישלתי/ })).toHaveAttribute("href", "#rate");
  unmount();

  renderWithProviders(<Cooked recipeId="r1" signedIn viewerId="me" canRate={false} />);
  await userEvent.setup().click(await screen.findByRole("button", { name: /בישלתי/ }));
  expect(screen.getByPlaceholderText(/ספרו מה יצא/)).toBeVisible();
});
