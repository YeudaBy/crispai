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
