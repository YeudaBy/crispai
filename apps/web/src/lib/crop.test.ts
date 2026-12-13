import { describe, expect, it } from "vitest";

import { clampOffset, coverScale, cropRect, zoomAround } from "./crop";

const photo = { width: 2000, height: 1000 };
const square = { width: 300, height: 300 };

describe("crop", () => {
  it("covers the frame with the photo's shorter side at zoom 1", () => {
    expect(coverScale(photo, square, 1)).toBe(0.3);
    expect(cropRect(photo, square, 1, { x: 0, y: 0 })).toEqual({
      x: 500,
      y: 0,
      width: 1000,
      height: 1000,
    });
  });

  it("stops the photo at its edges", () => {
    // 600 x 300 on screen in a 300 frame: 150 px to spare on each side, none up and down.
    expect(clampOffset(photo, square, 1, { x: 400, y: 50 })).toEqual({ x: 150, y: 0 });
    expect(cropRect(photo, square, 1, { x: 400, y: 0 })).toMatchObject({ x: 0, width: 1000 });
    expect(cropRect(photo, square, 1, { x: -400, y: 0 })).toMatchObject({ x: 1000 });
  });

  it("shows less of the photo when zoomed in", () => {
    const rect = cropRect(photo, square, 2, { x: 0, y: 0 });
    expect(rect).toEqual({ x: 750, y: 250, width: 500, height: 500 });
  });

  it("fits a wide banner frame", () => {
    const banner = { width: 900, height: 300 };
    const tall = { width: 1000, height: 1500 };
    const rect = cropRect(tall, banner, 1, { x: 0, y: 0 });
    expect(rect.width).toBeCloseTo(1000);
    expect(rect.height).toBeCloseTo(333.33, 1);
    expect(rect.y).toBeCloseTo(583.33, 1);
  });

  it("zooms around a point and stays within limits", () => {
    const start = { zoom: 1, offset: { x: 0, y: 0 } };
    const zoomed = zoomAround(photo, square, start, 2, { x: 100, y: 0 });
    expect(zoomed).toEqual({ zoom: 2, offset: { x: -100, y: 0 } });
    expect(zoomAround(photo, square, zoomed, 9).zoom).toBe(4);
    expect(zoomAround(photo, square, zoomed, 0.5)).toEqual({ zoom: 1, offset: { x: -50, y: 0 } });
  });
});
