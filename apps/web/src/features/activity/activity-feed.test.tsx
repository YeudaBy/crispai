import { screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";

import { renderWithProviders } from "@/test/render";

import { ActivityFeed } from "./activity-feed";

const get = vi.fn();
vi.mock("@/lib/api/browser", () => ({
  browserApi: { GET: (...a: unknown[]) => get(...a) },
}));

const person = (id: string, name: string) => ({
  id,
  handle: name.toLowerCase(),
  display_name: name,
  avatar_url: null,
  default_avatar: "whisk" as const,
  is_verified_creator: false,
});
const yeuda = person("a1", "Yeuda");
const sarah = person("u2", "Sarah");
const recipe = {
  id: "r1",
  slug: "yeast-cake",
  title: "עוגת שמרים",
  language: "he",
  cover: null,
  author: yeuda,
};
const item = (
  over: Partial<{ id: string; kind: "cooked" | "published" | "commented"; actor: unknown }>,
) => ({
  id: "cooked:p1",
  kind: "cooked" as const,
  actor: sarah,
  recipe,
  photo: null,
  text: "יצא מעולה",
  created_at: "2026-12-10T10:00:00Z",
  ...over,
});

it("tells who cooked what, from whose recipe, and loads more", async () => {
  get.mockResolvedValue({
    data: {
      items: [item({ id: "commented:c1", kind: "commented", actor: null })],
      next_cursor: null,
    },
    response: new Response(null),
  });
  renderWithProviders(
    <ActivityFeed scope="everyone" initial={{ items: [item({}) as never], next_cursor: "next" }} />,
  );
  const [first] = screen.getAllByRole("article");
  expect(within(first!).getByRole("link", { name: "Sarah" })).toHaveAttribute("href", "/@sarah");
  expect(within(first!).getByText("הכנתי את")).toBeVisible();
  expect(within(first!).getByRole("link", { name: "עוגת שמרים" })).toHaveAttribute(
    "href",
    "/r/r1-yeast-cake",
  );
  expect(within(first!).getAllByText("מהמתכון של Yeuda").length).toBeGreaterThan(0);

  await userEvent.click(screen.getByRole("button", { name: "טעינת עוד" }));
  const anonymous = (await screen.findAllByRole("article"))[1]!;
  // Anonymous activity has no name and no link to a profile.
  expect(within(anonymous).getByText("מישהו")).toBeVisible();
  expect(within(anonymous).queryByRole("link", { name: /sarah/i })).toBeNull();
  expect(get).toHaveBeenCalledWith("/v1/feed/activity", {
    params: { query: { scope: "everyone", cursor: "next" } },
  });
  expect(screen.queryByRole("button", { name: "טעינת עוד" })).toBeNull();
});

it("says what to do when the people you follow have been quiet", () => {
  renderWithProviders(
    <ActivityFeed scope="following" initial={{ items: [], next_cursor: null }} />,
  );
  expect(screen.getByText("עוד שקט אצל מי שאתם עוקבים אחריו")).toBeVisible();
});
