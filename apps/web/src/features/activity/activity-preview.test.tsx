import { screen } from "@testing-library/react";

import { renderWithProviders } from "@/test/render";

import { ActivityPreview } from "./activity-preview";

const sarah = {
  id: "u2",
  handle: "sarah",
  display_name: "Sarah",
  avatar_url: null,
  default_avatar: "whisk" as const,
  is_verified_creator: false,
};
const recipe = {
  id: "r1",
  slug: "cake",
  title: "עוגה",
  language: "he",
  cover: null,
  author: sarah,
};

it("shows the end of the chat and a way into the rest", () => {
  renderWithProviders(
    <ActivityPreview
      items={[
        {
          id: "cooked:p1",
          kind: "cooked",
          actor: sarah,
          recipe,
          photo: null,
          text: "יצא מעולה",
          target_id: "c1",
          reactions: { counts: [] },
          created_at: "2026-12-10T10:00:00Z",
        },
      ]}
    />,
  );
  expect(screen.getByRole("article", { name: "Sarah: עוגה" })).toBeVisible();
  expect(screen.getByText("יצא מעולה")).toBeVisible();
  expect(screen.getByRole("link", { name: "לכל השיחה" })).toHaveAttribute(
    "href",
    "/feed?tab=everyone",
  );
});

it("stays out of the way when the chat is empty", () => {
  renderWithProviders(<ActivityPreview items={[]} />);
  expect(screen.queryByRole("link", { name: "לכל השיחה" })).toBeNull();
});

it("says they made it when a cooked post has no words", () => {
  renderWithProviders(
    <ActivityPreview
      items={[
        {
          id: "cooked:p2",
          kind: "cooked",
          actor: sarah,
          recipe,
          photo: null,
          text: null,
          target_id: "c1",
          reactions: { counts: [] },
          created_at: "2026-12-10T10:00:00Z",
        },
      ]}
    />,
  );
  expect(screen.getByText("הכנתי את זה עכשיו")).toBeVisible();
});
