import { describe, expect, it } from "vitest";

import imageLoader, { variantFor } from "./image-loader";

const base = "https://crispai.example/media/u/a/b";

describe("imageLoader", () => {
  it("picks the smallest stored size that covers the requested width", () => {
    expect(variantFor(160)).toBe("thumb");
    expect(variantFor(320)).toBe("thumb");
    expect(variantFor(321)).toBe("md");
    expect(variantFor(800)).toBe("md");
    expect(variantFor(1600)).toBe("lg");
    expect(variantFor(3840)).toBe("lg");
  });

  it("rewrites any stored size to the one that fits", () => {
    expect(imageLoader({ src: `${base}/lg.webp`, width: 320 })).toBe(`${base}/thumb.webp`);
    expect(imageLoader({ src: `${base}/thumb.webp`, width: 1600 })).toBe(`${base}/lg.webp`);
    expect(imageLoader({ src: `${base}/md.webp`, width: 800 })).toBe(`${base}/md.webp`);
  });

  it("leaves other images alone", () => {
    expect(imageLoader({ src: "/icon.svg", width: 64 })).toBe("/icon.svg");
    expect(imageLoader({ src: `${base}/video.mp4`, width: 800 })).toBe(`${base}/video.mp4`);
    expect(imageLoader({ src: "https://x.example/lg.webp.png", width: 320 })).toBe(
      "https://x.example/lg.webp.png",
    );
  });
});
