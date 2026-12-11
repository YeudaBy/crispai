import { describe, expect, it } from "vitest";

import { imageSrc } from "./media";

describe("imageSrc", () => {
  it("picks the requested size", () => {
    const image = {
      url: "/lg.webp",
      urls: { thumb: "/thumb.webp", md: "/md.webp", lg: "/lg.webp" },
    };
    expect(imageSrc(image, "md")).toBe("/md.webp");
    expect(imageSrc(image, "thumb")).toBe("/thumb.webp");
  });

  it("falls back to the default URL when sizes are missing", () => {
    expect(imageSrc({ url: "/lg.webp" }, "md")).toBe("/lg.webp");
    expect(imageSrc({ url: "/lg.webp", urls: {} }, "thumb")).toBe("/lg.webp");
  });

  it("returns nothing for a photo that isn't ready", () => {
    expect(imageSrc({ url: null }, "md")).toBeUndefined();
    expect(imageSrc(null, "md")).toBeUndefined();
  });
});
