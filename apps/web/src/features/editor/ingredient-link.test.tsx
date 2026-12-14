import { screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import { browserApi } from "@/lib/api/browser";
import { renderWithProviders } from "@/test/render";

import { IngredientLink } from "./ingredient-link";

vi.mock("@/lib/api/browser", () => ({ browserApi: { GET: vi.fn(), POST: vi.fn() } }));

const flour = {
  id: "c-flour",
  slug: "flour",
  name: "קמח",
  name_plural: null,
  category: "baking",
  image_url: "https://api.example/v1/ingredients/images/flour.svg?v=1",
};

describe("IngredientLink", () => {
  it("shows the automatic match and lets the author remove it", async () => {
    const onChoose = vi.fn();
    renderWithProviders(
      <IngredientLink line="2 כוסות קמח" current={flour} chosen={undefined} onChoose={onChoose} />,
    );
    expect(screen.getByRole("button", { name: /מקושרת לקמח/ })).toBeInTheDocument();
    await userEvent.click(screen.getByRole("button", { name: /להסיר את הרכיב/ }));
    expect(onChoose).toHaveBeenCalledWith(null);
  });

  it("searches the catalog and picks an item", async () => {
    vi.mocked(browserApi.GET).mockResolvedValue({
      data: [flour],
      response: new Response(),
    } as never);
    const onChoose = vi.fn();
    renderWithProviders(
      <IngredientLink
        line="2 כוסות קמח"
        search="קמח"
        current={null}
        chosen={undefined}
        onChoose={onChoose}
      />,
    );
    await userEvent.click(screen.getByRole("button", { name: /לבחור רכיב/ }));
    const pick = await screen.findByRole("button", { name: "קמח" });
    expect(browserApi.GET).toHaveBeenCalledWith("/v1/ingredients", {
      params: { query: { q: "קמח", limit: 8 } },
    });
    await userEvent.click(pick);
    await waitFor(() => expect(onChoose).toHaveBeenCalledWith(flour));
  });
});
