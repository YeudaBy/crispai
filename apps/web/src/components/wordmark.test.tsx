import { render } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { Wordmark } from "./wordmark";

describe("Wordmark", () => {
  it("is decoration only when it has no title", () => {
    const { container } = render(<Wordmark />);
    expect(container.querySelector("svg")).toHaveAttribute("aria-hidden", "true");
  });

  it("is a named image when it has a title", () => {
    const { getByRole } = render(<Wordmark title="Crispi" />);
    expect(getByRole("img", { name: "Crispi" })).toBeInTheDocument();
  });

  it("draws the letters in the text color, the hat in the accent and the leaf in green", () => {
    const { container } = render(<Wordmark />);
    expect(container.querySelector('[data-part="letters"]')).toHaveAttribute(
      "fill",
      "currentColor",
    );
    expect(container.querySelector('[data-part="hat"]')).toHaveAttribute(
      "stroke",
      "var(--wordmark-hat, var(--accent))",
    );
    expect(container.querySelector('[data-part="leaf"]')).toHaveAttribute(
      "fill",
      "var(--wordmark-leaf, var(--leaf))",
    );
  });
});
