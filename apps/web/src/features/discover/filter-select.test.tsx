import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it } from "vitest";

import { renderWithProviders } from "@/test/render";

import { FilterSelect } from "./filter-select";

const options = [
  { value: "soups", label: "מרקים" },
  { value: "cakes", label: "עוגות" },
];

function hidden(container: HTMLElement) {
  return container.querySelector<HTMLInputElement>('input[type="hidden"][name="category"]')!;
}

describe("FilterSelect", () => {
  it("submits an empty value while 'any' is chosen", () => {
    const { container } = renderWithProviders(
      <form>
        <FilterSelect
          name="category"
          label="קטגוריה"
          defaultValue=""
          anyLabel="כל הקטגוריות"
          options={options}
        />
      </form>,
    );
    expect(hidden(container).value).toBe("");
    expect(screen.getByRole("combobox", { name: "קטגוריה" })).toHaveTextContent("כל הקטגוריות");
  });

  it("opens a styled list and submits the picked value", async () => {
    const user = userEvent.setup();
    const { container } = renderWithProviders(
      <form>
        <FilterSelect
          name="category"
          label="קטגוריה"
          defaultValue=""
          anyLabel="כל הקטגוריות"
          options={options}
        />
      </form>,
    );
    await user.click(screen.getByRole("combobox", { name: "קטגוריה" }));
    await user.click(await screen.findByRole("option", { name: "עוגות" }));
    expect(hidden(container).value).toBe("cakes");
    expect(screen.getByRole("combobox", { name: "קטגוריה" })).toHaveTextContent("עוגות");
  });
});
