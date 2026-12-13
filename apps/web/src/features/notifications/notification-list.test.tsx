import { screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

import { NotificationList } from "./notification-list";

vi.mock("next/navigation", () => ({ useRouter: () => ({ refresh: vi.fn() }) }));

const base = {
  actor: null,
  entity_id: null,
  read: false,
  created_at: "2026-12-12T10:00:00Z",
};

describe("NotificationList", () => {
  it("shows a team announcement with its own title, text and link", () => {
    renderWithProviders(
      <NotificationList
        initial={{
          items: [
            {
              ...base,
              id: "n1",
              type: "system",
              entity_type: "announcement",
              data: { title: "מצב שף חדש", body: "אפשר להגדיל את הטקסט", url: "/recipes" },
            },
            {
              ...base,
              id: "n2",
              type: "system",
              entity_type: "announcement",
              data: { title: "קישור חיצוני", body: "", url: "https://example.com" },
            },
          ],
          next_cursor: null,
        }}
      />,
    );
    const link = screen.getByRole("link", { name: /מצב שף חדש/ });
    expect(link).toHaveAttribute("href", "/recipes");
    expect(link).toHaveTextContent("אפשר להגדיל את הטקסט");
    // Only paths on this site: anything else opens the notifications page.
    expect(screen.getByRole("link", { name: /קישור חיצוני/ })).toHaveAttribute(
      "href",
      "/notifications",
    );
  });
});
