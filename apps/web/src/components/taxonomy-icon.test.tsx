import { render } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import {
  CATEGORY_ICON_KEYS,
  CUISINE_ICON_KEYS,
  DIET_ICON_KEYS,
  DIFFICULTY_ICON_KEYS,
} from "@/generated/taxonomy-icons";

import { ChipSelect } from "./chip-select";
import { hasTaxonomyIcon, TaxonomyIcon } from "./taxonomy-icon";

describe("TaxonomyIcon", () => {
  it("has a drawing for every category, cuisine, dietary flag and difficulty the API knows", () => {
    // Keep in step with apps/api/app/modules/taxonomy/reference_data.py.
    expect([...CATEGORY_ICON_KEYS]).toEqual([
      "breakfast", "main", "soup", "salad", "side", "baking", "dessert", "snack", "drink", "sauce",
    ]); // prettier-ignore
    expect(CUISINE_ICON_KEYS).toHaveLength(11);
    expect(DIET_ICON_KEYS).toContain("kosher_dairy");
    expect([...DIFFICULTY_ICON_KEYS]).toEqual(["easy", "medium", "hard"]);
    expect(hasTaxonomyIcon("all")).toBe(true);
    expect(hasTaxonomyIcon("toString")).toBe(false);
    expect(hasTaxonomyIcon("unknown_slug")).toBe(false);
  });

  it("is decoration only, with one detail in the accent", () => {
    const { container } = render(<TaxonomyIcon name="soup" />);
    expect(container.querySelector("svg")).toHaveAttribute("aria-hidden", "true");
    expect(container.querySelector(".text-accent path")).not.toBeNull();
  });

  it("draws everything in the text colour when mono", () => {
    const { container } = render(<TaxonomyIcon name="vegan" mono />);
    expect(container.querySelector(".text-accent")).toBeNull();
  });

  it("fills one, two or three bars for the difficulty", () => {
    const filled = (name: "easy" | "medium" | "hard") =>
      render(<TaxonomyIcon name={name} />).container.querySelectorAll('[fill="currentColor"] path')
        .length;
    expect([filled("easy"), filled("medium"), filled("hard")]).toEqual([1, 2, 3]);
  });
});

describe("ChipSelect withIcons", () => {
  it("shows the drawing until the chip is picked, then the check", () => {
    const { container } = render(
      <ChipSelect
        legend="תזונה"
        withIcons
        options={[
          { value: "vegan", label: "טבעוני" },
          { value: "parve", label: "פרווה" },
          { value: "custom", label: "אחר" },
        ]}
        value={["parve"]}
        onChange={() => {}}
      />,
    );
    expect(container.querySelector('[data-icon="vegan"]')).not.toBeNull();
    expect(container.querySelector('[data-icon="parve"]')).toBeNull();
    expect(container.querySelectorAll("svg[data-icon]")).toHaveLength(1);
  });
});
