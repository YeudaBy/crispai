/**
 * Hands-free-ish navigation: big tap zones, swipes, keyboard and page-turner pedals
 * (which send arrow / page keys). In RTL, "forward" is to the left.
 */
export type NavAction = "next" | "prev" | null;
export type Direction = "ltr" | "rtl";

export function keyAction(key: string, dir: Direction): NavAction {
  switch (key) {
    case " ":
    case "PageDown":
    case "Enter":
      return "next";
    case "PageUp":
    case "Backspace":
      return "prev";
    case "ArrowRight":
      return dir === "rtl" ? "prev" : "next";
    case "ArrowLeft":
      return dir === "rtl" ? "next" : "prev";
    default:
      return null;
  }
}

/** Outer thirds of the screen navigate; the middle third does nothing (reading area). */
export function tapAction(x: number, width: number, dir: Direction): NavAction {
  if (width <= 0) return null;
  const ratio = x / width;
  const side = ratio < 1 / 3 ? "left" : ratio > 2 / 3 ? "right" : null;
  if (side === null) return null;
  if (dir === "rtl") return side === "left" ? "next" : "prev";
  return side === "right" ? "next" : "prev";
}

const SWIPE_MIN_PX = 60;

/** A mostly-horizontal swipe. Swiping toward the reading start goes forward. */
export function swipeAction(dx: number, dy: number, dir: Direction): NavAction {
  if (Math.abs(dx) < SWIPE_MIN_PX || Math.abs(dy) > Math.abs(dx) * 0.6) return null;
  const towardLeft = dx < 0;
  if (dir === "rtl") return towardLeft ? "prev" : "next";
  return towardLeft ? "next" : "prev";
}
