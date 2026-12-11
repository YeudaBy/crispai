import { fireEvent, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { useState } from "react";
import { describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

import type { StepTime } from "./model";
import { StepTimeControl } from "./step-time";

function Harness({ onChange }: { onChange: (time: StepTime | null) => void }) {
  const [value, setValue] = useState<StepTime | undefined>(undefined);
  return (
    <StepTimeControl
      name="שלב 2"
      value={value}
      onChange={(time) => {
        setValue(time ?? undefined);
        onChange(time);
      }}
    />
  );
}

describe("StepTimeControl", () => {
  it("sets a step's minutes and what they count towards, and clears them at zero", async () => {
    const onChange = vi.fn();
    renderWithProviders(<Harness onChange={onChange} />);
    const pill = screen.getByRole("button", { name: "זמן לשלב 2" });
    expect(pill).toHaveTextContent("זמן לשלב");
    await userEvent.click(pill);

    await userEvent.click(screen.getByRole("button", { name: "המתנה" }));
    const thumb = screen.getByRole("slider", { name: "כמה זמן לוקח השלב" });
    fireEvent.keyDown(thumb, { key: "ArrowUp" });
    expect(onChange).toHaveBeenLastCalledWith({ minutes: 5, kind: "rest" });
    expect(pill).toHaveTextContent("5 דק׳ · המתנה");

    await userEvent.click(screen.getByRole("button", { name: "עבודה" }));
    expect(onChange).toHaveBeenLastCalledWith({ minutes: 5, kind: "prep" });

    fireEvent.keyDown(thumb, { key: "Home" });
    expect(onChange).toHaveBeenLastCalledWith(null);
    expect(pill).toHaveTextContent("זמן לשלב");
  });
});
