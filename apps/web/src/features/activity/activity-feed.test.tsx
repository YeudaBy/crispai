import { screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";

import { renderWithProviders } from "@/test/render";

import { ActivityFeed } from "./activity-feed";

const get = vi.fn();
vi.mock("@/lib/api/browser", () => ({
  browserApi: { GET: (...a: unknown[]) => get(...a) },
}));
// Each message carries emoji reactions, whose sign-in prompt needs the router.
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn() }),
  usePathname: () => "/feed",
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
  over: Partial<{
    id: string;
    kind: "cooked" | "published" | "commented";
    actor: unknown;
    created_at: string;
  }>,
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

it("shows the feed as a chat: oldest first, earlier messages above, own posts marked", async () => {
  get.mockResolvedValue({
    data: {
      items: [
        item({
          id: "commented:c1",
          kind: "commented",
          actor: null,
          created_at: "2026-12-09T08:00:00Z",
        }),
      ],
      next_cursor: null,
    },
    response: new Response(null),
  });
  const { container } = renderWithProviders(
    <ActivityFeed
      scope="everyone"
      viewerId="a1"
      initial={{
        items: [
          item({ id: "published:r2", kind: "published", actor: yeuda }) as never,
          item({}) as never,
        ],
        next_cursor: "next",
      }}
    />,
  );
  // A quiet doodle wallpaper sits behind the messages.
  expect(container.querySelector(".chat-wallpaper")).toHaveAttribute("aria-hidden", "true");
  const [sarahs, mine] = screen.getAllByRole("article");
  // The API sends newest first; the chat reads top to bottom, oldest first.
  expect(within(sarahs!).getByRole("link", { name: "Sarah" })).toHaveAttribute("href", "/@sarah");
  // The recipe leads as a quote, so the message is just their words.
  expect(within(sarahs!).getByRole("link", { name: /עוגת שמרים/ })).toHaveAttribute(
    "href",
    "/r/r1-yeast-cake",
  );
  expect(within(sarahs!).getByText("יצא מעולה")).toBeVisible();
  expect(within(sarahs!).queryByText(/הכנתי את/)).toBeNull();
  // Their own new recipe, with no cover, is quoted too.
  expect(within(mine!).getByText("פרסמתי מתכון חדש")).toBeVisible();
  expect(within(sarahs!).getAllByText("מהמתכון של Yeuda").length).toBeGreaterThan(0);
  expect(within(sarahs!).getByText("12:00")).toBeVisible();
  // The viewer's own message carries no name: it is theirs.
  expect(within(mine!).queryByRole("link", { name: "Yeuda" })).toBeNull();
  // Every message can take an emoji reaction.
  expect(within(sarahs!).getByRole("button", { name: "להגיב באימוג׳י" })).toBeVisible();
  expect(within(mine!).getByRole("button", { name: "להגיב באימוג׳י" })).toBeVisible();

  await userEvent.click(screen.getByRole("button", { name: "הודעות קודמות" }));
  const anonymous = (await screen.findAllByRole("article"))[0]!;
  // Anonymous activity has no name link and no link to a profile, and lands above.
  expect(within(anonymous).getByText("מישהו")).toBeVisible();
  expect(within(anonymous).queryByRole("link", { name: /sarah/i })).toBeNull();
  expect(get).toHaveBeenCalledWith("/v1/feed/activity", {
    params: { query: { scope: "everyone", cursor: "next" } },
  });
  expect(screen.queryByRole("button", { name: "הודעות קודמות" })).toBeNull();
  expect(screen.getByText("זו תחילת השיחה")).toBeVisible();
  expect(screen.getAllByRole("separator").length).toBe(2);
});

it("says what to do when the people you follow have been quiet", () => {
  renderWithProviders(
    <ActivityFeed scope="following" initial={{ items: [], next_cursor: null }} />,
  );
  expect(screen.getByText("עוד שקט אצל מי שאתם עוקבים אחריו")).toBeVisible();
});
