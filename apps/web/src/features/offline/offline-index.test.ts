import { describe, expect, it } from "vitest";

import { needsRefresh, type OfflineIndex } from "./offline-index";

const a = { path: "/r/1-a", title: "A" };
const b = { path: "/r/2-b", title: "B" };
const now = 10 * 60 * 60 * 1000;
const fresh: OfflineIndex = { user: "u1", recipes: [a, b], updatedAt: now - 1000 };

describe("needsRefresh", () => {
  it("refreshes when nothing is kept yet or another user's pages are", () => {
    expect(needsRefresh(null, "u1", [a], now)).toBe(true);
    expect(needsRefresh({ ...fresh, user: "u2" }, "u1", [a, b], now)).toBe(true);
  });

  it("refreshes when the saved set changed, in any order", () => {
    expect(needsRefresh(fresh, "u1", [b, a], now)).toBe(false);
    expect(needsRefresh(fresh, "u1", [a], now)).toBe(true);
    expect(needsRefresh(fresh, "u1", [a, { path: "/r/3-c", title: "C" }], now)).toBe(true);
  });

  it("refreshes an unchanged set after an hour, to pick up edits", () => {
    expect(needsRefresh({ ...fresh, updatedAt: now - 61 * 60 * 1000 }, "u1", [a, b], now)).toBe(
      true,
    );
  });
});
