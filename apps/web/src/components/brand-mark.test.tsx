import { render } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { BrandMark } from "./brand-mark";

describe("BrandMark", () => {
  it("is decoration only, with the leaf in the logo's green", () => {
    const { container } = render(<BrandMark />);
    const svg = container.querySelector("svg");
    expect(svg).toHaveAttribute("aria-hidden", "true");
    expect(container.querySelector('[data-part="leaf"]')).toHaveClass("fill-leaf");
  });

  it("keeps the leaf at small sizes and drops only its centre line", () => {
    const big = render(<BrandMark />).container;
    const small = render(<BrandMark small />).container;
    expect(small.querySelector('[data-part="leaf"]')).not.toBeNull();
    expect(small.querySelectorAll("path").length).toBe(big.querySelectorAll("path").length - 1);
  });

  it("cuts the leaf out with the colour it sits on", () => {
    const { container } = render(<BrandMark on="surface" />);
    expect(container.querySelector(".fill-surface")).not.toBeNull();
    expect(container.querySelector(".fill-bg")).toBeNull();
  });
});
