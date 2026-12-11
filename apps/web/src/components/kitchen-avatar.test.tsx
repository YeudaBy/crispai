import { render } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { UserAvatar } from "./kitchen-avatar";

describe("UserAvatar", () => {
  it("shows the uploaded photo when there is one", () => {
    const { container } = render(
      <UserAvatar
        user={{ display_name: "נועה", avatar_url: "/media/a.webp", default_avatar: "whisk" }}
      />,
    );
    expect(container.querySelector("img")).toHaveAttribute("src", "/media/a.webp");
    expect(container.querySelector("svg")).toBeNull();
  });

  it("falls back to the kitchen drawing, hidden from screen readers", () => {
    const { container } = render(
      <UserAvatar user={{ display_name: "נועה", avatar_url: null, default_avatar: "whisk" }} />,
    );
    expect(container.querySelector("img")).toBeNull();
    const svg = container.querySelector("svg");
    expect(svg).not.toBeNull();
    expect(container.firstElementChild).toHaveAttribute("aria-hidden", "true");
    // Thin lines at every size.
    expect(svg?.querySelector("path")).toHaveAttribute("vector-effect", "non-scaling-stroke");
  });
});
