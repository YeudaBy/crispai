/**
 * Geometry for cropping a photo inside a fixed frame. The photo always covers the frame: at
 * zoom 1 its shorter side fits the frame exactly, and moving it stops at its edges.
 */

export interface Size {
  width: number;
  height: number;
}
export interface Offset {
  x: number;
  y: number;
}

export const MIN_ZOOM = 1;
export const MAX_ZOOM = 4;

/** Frame pixels per photo pixel at this zoom. */
export function coverScale(image: Size, frame: Size, zoom: number): number {
  return Math.max(frame.width / image.width, frame.height / image.height) * zoom;
}

/** Keeps the photo's edges outside the frame. `offset` moves its center from the frame's. */
export function clampOffset(image: Size, frame: Size, zoom: number, offset: Offset): Offset {
  const scale = coverScale(image, frame, zoom);
  const maxX = Math.max(0, (image.width * scale - frame.width) / 2);
  const maxY = Math.max(0, (image.height * scale - frame.height) / 2);
  const clamp = (v: number, max: number) => Math.min(max, Math.max(-max, v)) || 0;
  return { x: clamp(offset.x, maxX), y: clamp(offset.y, maxY) };
}

/** The part of the photo, in its own pixels, that shows in the frame. */
export function cropRect(
  image: Size,
  frame: Size,
  zoom: number,
  offset: Offset,
): { x: number; y: number; width: number; height: number } {
  const scale = coverScale(image, frame, zoom);
  const { x, y } = clampOffset(image, frame, zoom, offset);
  const left = (frame.width - image.width * scale) / 2 + x;
  const top = (frame.height - image.height * scale) / 2 + y;
  return {
    x: -left / scale || 0,
    y: -top / scale || 0,
    width: frame.width / scale,
    height: frame.height / scale,
  };
}

/** A zoom that keeps the point under `focus` (frame pixels from its center) in place. */
export function zoomAround(
  image: Size,
  frame: Size,
  from: { zoom: number; offset: Offset },
  zoom: number,
  focus: Offset = { x: 0, y: 0 },
): { zoom: number; offset: Offset } {
  const next = Math.min(MAX_ZOOM, Math.max(MIN_ZOOM, zoom));
  const ratio = next / from.zoom;
  const offset = {
    x: focus.x - (focus.x - from.offset.x) * ratio,
    y: focus.y - (focus.y - from.offset.y) * ratio,
  };
  return { zoom: next, offset: clampOffset(image, frame, next, offset) };
}
