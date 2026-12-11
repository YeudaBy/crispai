import { fireEvent, screen } from "@testing-library/react";
import { useState } from "react";
import { describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

import { MinutesSlider, stopsWith } from "./minutes-slider";

function Harness({ initial, onChange }: { initial: number; onChange?: (n: number) => void }) {
  const [value, setValue] = useState(initial);
  return (
    <MinutesSlider
      label="הכנה"
      noneLabel="לא צוין"
      value={value}
      onChange={(n) => {
        setValue(n);
        onChange?.(n);
      }}
    />
  );
}

describe("MinutesSlider", () => {
  it("reads the time the way people say it and moves to the next stop", () => {
    const onChange = vi.fn();
    renderWithProviders(<Harness initial={60} onChange={onChange} />);
    const thumb = screen.getByRole("slider", { name: "הכנה" });
    expect(thumb).toHaveAttribute("aria-valuetext", "שעה");

    fireEvent.keyDown(thumb, { key: "ArrowUp" });
    expect(onChange).toHaveBeenLastCalledWith(75);
    expect(screen.getByText("שעה ו-15 דק׳")).toBeInTheDocument();

    fireEvent.keyDown(thumb, { key: "Home" });
    expect(onChange).toHaveBeenLastCalledWith(0);
    expect(thumb).toHaveAttribute("aria-valuetext", "לא צוין");
  });

  it("starts at none", () => {
    renderWithProviders(<Harness initial={0} />);
    expect(screen.getByRole("slider", { name: "הכנה" })).toHaveAttribute(
      "aria-valuetext",
      "לא צוין",
    );
  });

  it("keeps an odd time from an older recipe as a stop of its own", () => {
    expect(stopsWith(23).slice(0, 7)).toEqual([0, 5, 10, 15, 20, 23, 25]);
    expect(stopsWith(25).filter((n) => n === 25)).toHaveLength(1);
  });
});
