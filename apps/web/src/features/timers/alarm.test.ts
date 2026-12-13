import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { startAlarm, stopAlarm } from "./alarm";

/** Android Chrome: notifications only through the service worker. */
class IllegalNotification {
  static permission: NotificationPermission = "granted";
  constructor() {
    throw new TypeError("Failed to construct 'Notification': Illegal constructor.");
  }
}

describe("timer alarm notification", () => {
  const showNotification = vi.fn(async () => undefined);
  const getNotifications = vi.fn(async () => [] as Notification[]);

  beforeEach(() => {
    vi.stubGlobal("Notification", IllegalNotification);
    Object.defineProperty(document, "visibilityState", { value: "hidden", configurable: true });
    Object.defineProperty(navigator, "serviceWorker", {
      configurable: true,
      value: { getRegistration: vi.fn(async () => ({ showNotification, getNotifications })) },
    });
    window.history.replaceState(null, "", "/r/shakshuka/cook");
  });

  afterEach(() => {
    stopAlarm();
    vi.unstubAllGlobals();
    showNotification.mockClear();
  });

  it("shows it through the service worker, linked back to the cooking page", async () => {
    expect(() => startAlarm("הטיימר הסתיים")).not.toThrow();
    await vi.waitFor(() => expect(showNotification).toHaveBeenCalledTimes(1));
    expect(showNotification).toHaveBeenCalledWith(
      "הטיימר הסתיים",
      expect.objectContaining({ data: { path: "/r/shakshuka/cook" } }),
    );
  });

  it("does not throw when there is no service worker either", async () => {
    Object.defineProperty(navigator, "serviceWorker", {
      configurable: true,
      value: { getRegistration: vi.fn(async () => undefined) },
    });
    const errors = vi.fn();
    window.addEventListener("unhandledrejection", errors);
    expect(() => startAlarm("הטיימר הסתיים")).not.toThrow();
    await new Promise((resolve) => setTimeout(resolve, 0));
    window.removeEventListener("unhandledrejection", errors);
    expect(errors).not.toHaveBeenCalled();
  });
});
