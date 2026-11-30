import { act, renderHook } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { useStoredSet } from "./use-stored-set";

describe("useStoredSet", () => {
  it("toggles, persists, and shares state between hooks with the same key", () => {
    const a = renderHook(() => useStoredSet("k"));
    const b = renderHook(() => useStoredSet("k"));
    act(() => a.result.current.toggle("x"));
    expect(a.result.current.values.has("x")).toBe(true);
    expect(b.result.current.values.has("x")).toBe(true);
    expect(JSON.parse(window.localStorage.getItem("k") ?? "[]")).toEqual(["x"]);
    act(() => a.result.current.toggle("x"));
    expect(window.localStorage.getItem("k")).toBeNull();
  });

  it("ignores corrupted storage", () => {
    window.localStorage.setItem("bad", "{not json");
    const { result } = renderHook(() => useStoredSet("bad"));
    expect(result.current.values.size).toBe(0);
  });

  it("clear empties the set", () => {
    window.localStorage.setItem("c", JSON.stringify(["a", "b"]));
    const { result } = renderHook(() => useStoredSet("c"));
    expect(result.current.values.size).toBe(2);
    act(() => result.current.clear());
    expect(result.current.values.size).toBe(0);
  });
});
