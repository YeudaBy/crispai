import { act, render, screen } from "@testing-library/react";

import { RecipeHero } from "./recipe-hero";

it("keeps the photo behind the sheet and fades it as the page scrolls", () => {
  vi.spyOn(window, "requestAnimationFrame").mockImplementation((cb) => {
    cb(0);
    return 1;
  });
  const { container } = render(
    <RecipeHero src="/photo.jpg" alt="שקשוקה" width={1600} height={1067}>
      <h1>שקשוקה</h1>
    </RecipeHero>,
  );
  const root = container.firstElementChild as HTMLElement;
  expect(screen.getByRole("img", { name: "שקשוקה" })).toBeInTheDocument();
  expect(screen.getByRole("heading", { name: "שקשוקה" })).toBeInTheDocument();
  expect(root.style.getPropertyValue("--photo-opacity")).toBe("1");
  expect(root.style.getPropertyValue("--sheet-radius")).toBe("28px");

  // The sheet has scrolled well past the photo (jsdom lays nothing out, so say so).
  vi.spyOn(screen.getByTestId("recipe-photo"), "offsetHeight", "get").mockReturnValue(400);
  vi.spyOn(root, "getBoundingClientRect").mockReturnValue({ top: -400 } as DOMRect);
  act(() => {
    window.dispatchEvent(new Event("scroll"));
  });
  expect(root.style.getPropertyValue("--photo-opacity")).toBe("0");
  expect(root.style.getPropertyValue("--sheet-radius")).toBe("0px");
});
