import { screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";

import type { RecipeSummary } from "@/features/discover/recipe-card";
import { renderWithProviders } from "@/test/render";

import { LockedActivity, ProfileActivity } from "./profile-activity";
import { pickFeatured, ProfileRecipes } from "./profile-recipes";

const get = vi.fn();
vi.mock("@/lib/api/browser", () => ({
  browserApi: { GET: (...a: unknown[]) => get(...a) },
}));
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn() }),
  usePathname: () => "/@dana",
}));

const dana = {
  id: "u1",
  handle: "dana",
  display_name: "דנה",
  avatar_url: null,
  default_avatar: "whisk" as const,
  is_verified_creator: false,
};
const recipe = (id: string, likes: number, over: Partial<RecipeSummary> = {}) =>
  ({
    id,
    slug: id,
    title: `מתכון ${id}`,
    description: null,
    cover: { media_id: `m${id}`, kind: "image", url: `https://img.test/${id}.jpg` },
    author: dana,
    total_minutes: 35,
    status: "published",
    visibility: "public",
    stats: {
      likes,
      saves: 0,
      comments: 0,
      cooked: 23,
      forks: 0,
      rating_avg: "4.8",
      rating_count: 5,
    },
    ...over,
  }) as unknown as RecipeSummary;

describe("profile recipes", () => {
  it("leads with the most-liked recipe once there are enough to pick from", () => {
    const list = [recipe("a", 3), recipe("b", 40), recipe("c", 9), recipe("d", 1)];
    const { featured, rest } = pickFeatured(list);
    expect(featured?.id).toBe("b");
    expect(rest.map((r) => r.id)).toEqual(["a", "c", "d"]);
    // Three recipes, or none liked yet: no pick, just the grid.
    expect(pickFeatured(list.slice(0, 3)).featured).toBeNull();
    expect(
      pickFeatured(list.map((r) => ({ ...r, stats: { ...r.stats, likes: 0 } }))).featured,
    ).toBeNull();
  });

  it("shows the time on the photo and the rating and cooked count under the title", () => {
    renderWithProviders(
      <ProfileRecipes
        recipes={[recipe("a", 3), recipe("b", 40), recipe("c", 9), recipe("d", 1)]}
      />,
    );
    expect(screen.getByText("הכי אהוב")).toBeInTheDocument();
    const card = screen.getByRole("link", { name: "מתכון a" }).closest("article")!;
    expect(within(card as HTMLElement).getByText("4.8")).toBeInTheDocument();
    expect(within(card as HTMLElement).getByText("הכינו 23 פעמים")).toBeInTheDocument();
    expect(within(card as HTMLElement).getByText(/35/)).toBeInTheDocument();
  });
});

const item = (id: string, at: string) => ({
  id: `cooked:${id}`,
  kind: "cooked" as const,
  actor: dana,
  recipe: { id: "r1", slug: "challah", title: "חלה", language: "he", cover: null, author: dana },
  photo: null,
  text: `בישלתי ${id}`,
  target_id: id,
  reactions: { counts: [], mine: null },
  created_at: at,
});

describe("profile activity", () => {
  beforeEach(() => get.mockReset());

  it("lists the member's activity newest first and loads more on request", async () => {
    get.mockResolvedValue({
      data: { items: [item("p0", "2026-12-08T09:00:00Z")], next_cursor: null },
      response: new Response(null),
    });
    renderWithProviders(
      <ProfileActivity
        userId="u1"
        initial={{
          items: [item("p2", "2026-12-10T09:00:00Z"), item("p1", "2026-12-09T09:00:00Z")] as never,
          next_cursor: "next",
        }}
        isMe={false}
        visibility="public"
        signedIn={false}
      />,
    );
    const texts = () => screen.getAllByText(/^בישלתי /).map((el) => el.textContent);
    expect(texts()).toEqual(["בישלתי p2", "בישלתי p1"]);
    // The profile is the member's own page: no name over each bubble.
    expect(screen.queryByRole("link", { name: "דנה" })).not.toBeInTheDocument();

    await userEvent.click(screen.getByRole("button", { name: "עוד" }));
    expect(get).toHaveBeenCalledWith("/v1/users/{user_id}/activity", {
      params: { path: { user_id: "u1" }, query: { cursor: "next" } },
    });
    expect(texts()).toEqual(["בישלתי p2", "בישלתי p1", "בישלתי p0"]);
    expect(screen.queryByRole("button", { name: "עוד" })).not.toBeInTheDocument();
  });

  it("tells members on their own profile who sees it", () => {
    renderWithProviders(
      <ProfileActivity
        userId="u1"
        initial={{ items: [], next_cursor: null }}
        isMe
        visibility="followers"
        signedIn
      />,
    );
    expect(screen.getByText("רק מי שעוקב אחריך רואה את זה")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "שינוי" })).toHaveAttribute(
      "href",
      "/settings#activity",
    );
  });

  it("shows a locked card to people who may not read it", () => {
    renderWithProviders(<LockedActivity name="דנה" />);
    expect(screen.getByText("רק מי שעוקב אחרי דנה רואה מה מתבשל כאן.")).toBeInTheDocument();
  });
});
