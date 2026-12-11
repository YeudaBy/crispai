import { describe, expect, it } from "vitest";

import { hasShareImages, shareImagePath, variantForFile } from "./share-image";

const recipe = {
  id: "01a22dbe-ae09-7489-a4d7-ed12fba14604",
  slug: "shakshuka",
  version: 4,
  status: "published",
  visibility: "public",
};

describe("recipe share images", () => {
  it("serves them under the recipe's own path, versioned", () => {
    expect(shareImagePath(recipe, "card")).toBe(
      "/r/01a22dbe-ae09-7489-a4d7-ed12fba14604-shakshuka/images/card.jpg?v=4",
    );
  });

  it("maps file names back to variants and rejects the rest", () => {
    expect(variantForFile("1x1.jpg")).toBe("1x1");
    expect(variantForFile("card.jpg")).toBe("card");
    expect(variantForFile("card.png")).toBeNull();
    expect(variantForFile("../card.jpg")).toBeNull();
  });

  it("exists only for published recipes anyone with the link can open", () => {
    expect(hasShareImages(recipe)).toBe(true);
    expect(hasShareImages({ ...recipe, visibility: "unlisted" })).toBe(true);
    expect(hasShareImages({ ...recipe, visibility: "private" })).toBe(false);
    expect(hasShareImages({ ...recipe, status: "draft" })).toBe(false);
  });
});
