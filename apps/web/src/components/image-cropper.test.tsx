import { fireEvent, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

import { ImageCropper } from "./image-cropper";

describe("ImageCropper", () => {
  const drawImage = vi.fn();
  beforeEach(() => {
    // jsdom does no layout and has no canvas: a 300 x 300 frame and a canvas that records.
    vi.spyOn(HTMLElement.prototype, "clientWidth", "get").mockReturnValue(300);
    vi.spyOn(HTMLElement.prototype, "clientHeight", "get").mockReturnValue(300);
    vi.spyOn(HTMLCanvasElement.prototype, "getContext").mockReturnValue({
      drawImage,
      imageSmoothingQuality: "low",
    } as never);
    vi.spyOn(HTMLCanvasElement.prototype, "toBlob").mockImplementation(function (done) {
      done(new Blob(["jpeg"], { type: "image/jpeg" }));
    });
  });
  afterEach(() => vi.restoreAllMocks());

  it("moves and zooms the photo, then saves the framed square", async () => {
    const onDone = vi.fn();
    renderWithProviders(
      <ImageCropper
        src="blob:photo"
        shape="circle"
        title="מיקום תמונת הפרופיל"
        onCancel={() => {}}
        onDone={onDone}
      />,
    );
    expect(screen.getByRole("dialog", { name: "מיקום תמונת הפרופיל" })).toBeInTheDocument();
    const img = document.querySelector("img")!;
    Object.defineProperty(img, "naturalWidth", { value: 2000 });
    Object.defineProperty(img, "naturalHeight", { value: 1000 });
    fireEvent.load(img);

    // 600 x 300 on screen: the photo can move 150 px each way, and stops there.
    const frame = screen.getByRole("group", { name: /גררו/ });
    fireEvent.keyDown(frame, { key: "ArrowRight", shiftKey: true });
    fireEvent.keyDown(frame, { key: "ArrowRight", shiftKey: true });
    fireEvent.keyDown(frame, { key: "ArrowRight", shiftKey: true });
    fireEvent.keyDown(frame, { key: "ArrowRight", shiftKey: true });
    fireEvent.keyDown(frame, { key: "ArrowRight", shiftKey: true });
    expect(img.style.left).toBe("0px");

    fireEvent.keyDown(frame, { key: "+" });
    expect(screen.getByRole("slider", { name: "הגדלה" })).toHaveAttribute("aria-valuetext", "125%");

    await userEvent.click(screen.getByRole("button", { name: "שמירה" }));
    expect(drawImage).toHaveBeenCalledTimes(1);
    const [, , , sw, sh, , , w, h] = drawImage.mock.calls[0]!;
    expect(sw).toBeCloseTo(800);
    expect(sh).toBeCloseTo(800);
    expect([w, h]).toEqual([640, 640]);
    const file = onDone.mock.calls[0]?.[0] as File;
    expect(file.type).toBe("image/jpeg");
  });
});
