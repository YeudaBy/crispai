import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { EMPTY_STATE_KEYS } from "@/generated/empty-states";

import { EmptyState } from "./empty-state";

describe("EmptyState", () => {
  it("shows the drawing, the title and the help line", () => {
    const { container } = render(
      <EmptyState art="notifications" title="שקט במטבח" body="כאן יופיעו התראות." />,
    );
    expect(screen.getByText("שקט במטבח")).toBeInTheDocument();
    expect(screen.getByText("כאן יופיעו התראות.")).toBeInTheDocument();
    expect(container.querySelector("svg")).toHaveAttribute("aria-hidden", "true");
  });

  it("has a drawing for every key", () => {
    for (const art of EMPTY_STATE_KEYS) {
      const { container, unmount } = render(<EmptyState art={art} title="x" />);
      expect(container.querySelectorAll("path").length).toBeGreaterThan(2);
      unmount();
    }
  });
});
