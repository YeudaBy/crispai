import { render } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { DEFAULT_AVATAR_KEYS } from "@/generated/default-avatars";

import { UserAvatar } from "./user-avatar";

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
  it("draws every kitchen drawing with a face: two eyes and a smile", () => {
    for (const key of DEFAULT_AVATAR_KEYS) {
      const { container, unmount } = render(
        <UserAvatar user={{ display_name: "x", default_avatar: key }} />,
      );
      const face = container.querySelector('[data-part="face"]');
      expect(face, key).not.toBeNull();
      expect(face!.querySelectorAll("path").length, key).toBe(3);
      unmount();
    }
  });

  it("draws the face larger on small avatars, so it doesn't vanish at 24-32px", () => {
    const user = { display_name: "x", default_avatar: "pot" as const };
    const big = render(<UserAvatar user={user} />).container;
    const small = render(<UserAvatar user={user} face="small" />).container;
    expect(big.querySelector('[data-part="face"]')).not.toHaveAttribute("transform");
    expect(small.querySelector('[data-part="face"]')?.getAttribute("transform")).toContain(
      "scale(1.7)",
    );
  });
});
