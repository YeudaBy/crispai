import { act, render, screen } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { TypedHeading } from "./typed-heading";

describe("TypedHeading", () => {
  beforeEach(() => {
    vi.useFakeTimers();
    window.matchMedia = vi.fn().mockReturnValue({ matches: false }) as never;
  });
  afterEach(() => vi.useRealTimers());

  it("gives the whole question to screen readers and types it on screen", () => {
    const { container } = render(<TypedHeading text="מה מבשלים?" />);
    expect(screen.getByRole("heading", { level: 1 })).toHaveTextContent("מה מבשלים?");
    const typed = () => container.querySelector("[aria-hidden] > .absolute")?.textContent;
    expect(typed()).toBe("");
    act(() => vi.advanceTimersByTime(45 * 3));
    expect(typed()).toBe("מה ");
    act(() => vi.advanceTimersByTime(45 * 20));
    expect(typed()).toBe("מה מבשלים?");
  });

  it("shows it whole to people who ask for less motion", () => {
    window.matchMedia = vi.fn().mockReturnValue({ matches: true }) as never;
    const { container } = render(<TypedHeading text="מה מבשלים?" />);
    act(() => vi.advanceTimersByTime(50));
    expect(container.querySelector("[aria-hidden] > .absolute")?.textContent).toBe("מה מבשלים?");
  });
});
