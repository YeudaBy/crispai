import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

import { SearchSort } from "./search-sort";

const push = vi.fn();
vi.mock("next/navigation", () => ({ useRouter: () => ({ push }) }));

beforeEach(() => push.mockReset());

describe("SearchSort", () => {
  it("reloads the results in the picked order and keeps the words and filters", async () => {
    const user = userEvent.setup();
    renderWithProviders(
      <SearchSort
        value="popular"
        query={{ sort: "popular", q: "פסטה", diet: ["vegan", "kosher_dairy"] }}
      />,
    );
    const trigger = screen.getByRole("combobox", { name: "מיון:" });
    expect(trigger).toHaveTextContent("הכי פופולרי");
    await user.click(trigger);
    await user.click(screen.getByRole("option", { name: "הכי מהיר" }));
    expect(push).toHaveBeenCalledWith(
      `/search?${new URLSearchParams([
        ["q", "פסטה"],
        ["diet", "vegan"],
        ["diet", "kosher_dairy"],
        ["sort", "quick"],
      ])}`,
    );
  });

  it("leaves the default order out of the address", async () => {
    const user = userEvent.setup();
    renderWithProviders(<SearchSort value="rating" query={{ sort: "rating" }} />);
    await user.click(screen.getByRole("combobox", { name: "מיון:" }));
    await user.click(screen.getByRole("option", { name: "הכי פופולרי" }));
    expect(push).toHaveBeenCalledWith("/search");
  });
});
