import { render, screen } from "@testing-library/react";

import { NativeSelect } from "./native-select";

it("is a real select with a decorative chevron", () => {
  render(
    <label>
      קושי
      <NativeSelect defaultValue="easy">
        <option value="easy">קל</option>
        <option value="hard">קשה</option>
      </NativeSelect>
    </label>,
  );
  const select = screen.getByRole("combobox", { name: "קושי" });
  expect(select.tagName).toBe("SELECT");
  expect(select).toHaveValue("easy");
  expect(select.parentElement!.querySelector("svg")).toHaveAttribute("aria-hidden");
});
