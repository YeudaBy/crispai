import "@testing-library/jest-dom/vitest";

import { cleanup } from "@testing-library/react";
import { afterAll, afterEach } from "vitest";

afterEach(() => {
  cleanup();
  window.localStorage.clear();
});

// A closed sonner toast clears itself 200 ms later. Give that timer time to run before the
// file's jsdom window is torn down, or it fails the run with "window is not defined".
afterAll(() => new Promise((resolve) => setTimeout(resolve, 250)));

// jsdom lacks the pointer-capture and scrolling APIs that Radix (shadcn/ui) popovers call.
if (!Element.prototype.hasPointerCapture) {
  Element.prototype.hasPointerCapture = () => false;
  Element.prototype.setPointerCapture = () => {};
  Element.prototype.releasePointerCapture = () => {};
}
if (!Element.prototype.scrollIntoView) Element.prototype.scrollIntoView = () => {};
// Radix Checkbox and Switch measure themselves with ResizeObserver, which jsdom lacks.
if (!globalThis.ResizeObserver) {
  globalThis.ResizeObserver = class {
    observe() {}
    unobserve() {}
    disconnect() {}
  };
}
