import { screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { renderWithProviders } from "@/test/render";

import { DietBadges } from "./diet-badges";

describe("DietBadges", () => {
  it("links a flag to its browse page and a tag to a search", () => {
    renderWithProviders(<DietBadges flags={["gluten_free"]} tags={["חנוכה"]} />);
    expect(screen.getByRole("link", { name: "ללא גלוטן" })).toHaveAttribute(
      "href",
      "/diets/gluten-free",
    );
    expect(screen.getByRole("link", { name: "#חנוכה" })).toHaveAttribute(
      "href",
      `/search?q=${encodeURIComponent("חנוכה")}`,
    );
  });

  it("shows nothing without flags or tags", () => {
    const { container } = renderWithProviders(<DietBadges flags={[]} />);
    expect(container.querySelector("ul")).toBeNull();
  });
});
