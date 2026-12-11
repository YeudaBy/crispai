import { screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { renderWithProviders } from "@/test/render";

import { LegalNote } from "./legal-note";

describe("LegalNote", () => {
  it("links the terms and the privacy policy", () => {
    renderWithProviders(<LegalNote />);
    expect(screen.getByRole("link", { name: "תנאי השימוש" })).toHaveAttribute("href", "/terms");
    expect(screen.getByRole("link", { name: "מדיניות הפרטיות" })).toHaveAttribute(
      "href",
      "/privacy",
    );
  });
});
