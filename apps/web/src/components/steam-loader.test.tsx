import { screen } from "@testing-library/react";

import { renderWithProviders } from "@/test/render";

import { SteamLoader } from "./steam-loader";

it("announces loading and draws steam over five dishes", () => {
  const { container } = renderWithProviders(<SteamLoader />);
  expect(screen.getByRole("status")).toHaveTextContent("רגע, זה על האש…");
  expect(container.querySelectorAll("[data-steam]")).toHaveLength(3);
  expect(container.querySelectorAll("[data-dish]")).toHaveLength(5);
});

it("can name what is loading and show it", () => {
  renderWithProviders(<SteamLoader label="טוענים מתכונים" showLabel />);
  expect(screen.getByText("טוענים מתכונים")).not.toHaveClass("sr-only");
});
