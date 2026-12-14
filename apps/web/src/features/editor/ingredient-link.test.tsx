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
  pending: false,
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

  it("adds a new ingredient when the catalog has no such name", async () => {
    vi.mocked(browserApi.GET).mockResolvedValue({
      data: [flour],
      response: new Response(),
    } as never);
    const zaatar = {
      ...flour,
      id: "c-zaatar",
      slug: "user-1",
      name: "זעתר טרי",
      category: null,
      pending: true,
    };
    vi.mocked(browserApi.POST).mockResolvedValue({
      data: zaatar,
      response: new Response(null, { status: 201 }),
    } as never);
    const onChoose = vi.fn();
    renderWithProviders(
      <IngredientLink
        line="חופן זעתר טרי"
        search="זעתר טרי"
        current={null}
        chosen={undefined}
        onChoose={onChoose}
      />,
    );
    await userEvent.click(screen.getByRole("button", { name: /לבחור רכיב/ }));
    await userEvent.click(
      await screen.findByRole("button", { name: "להוסיף את „זעתר טרי” כרכיב חדש" }),
    );
    expect(browserApi.POST).toHaveBeenCalledWith("/v1/ingredients", {
      body: { name: "זעתר טרי" },
    });
    await waitFor(() => expect(onChoose).toHaveBeenCalledWith(zaatar));
  });

  it("offers no new ingredient when one has this exact name, and marks waiting ones", async () => {
    vi.mocked(browserApi.GET).mockResolvedValue({
      data: [flour, { ...flour, id: "c-mine", name: "קמח שלי", pending: true }],
      response: new Response(),
    } as never);
    renderWithProviders(
      <IngredientLink
        line="קמח"
        search="קמח"
        current={null}
        chosen={undefined}
        onChoose={vi.fn()}
      />,
    );
    await userEvent.click(screen.getByRole("button", { name: /לבחור רכיב/ }));
    expect(
      await screen.findByRole("button", { name: /קמח שלי.*ממתין לאישור/ }),
    ).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: /כרכיב חדש/ })).not.toBeInTheDocument();
  });
});
