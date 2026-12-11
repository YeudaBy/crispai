import { screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { renderWithProviders } from "@/test/render";

import { SearchBox } from "./search-box";

describe("SearchBox", () => {
  it("submits with an icon button that still has a spoken name", () => {
    renderWithProviders(<SearchBox placeholder="מתכון, מצרך או שף" />);
    const button = screen.getByRole("button", { name: "חיפוש" });
    expect(button).toHaveAttribute("type", "submit");
    expect(button.textContent).toBe("");
    expect(screen.getByRole("searchbox", { name: /./ })).toHaveAttribute("name", "q");
  });
});
