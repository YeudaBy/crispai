import { fireEvent, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";

import { renderWithProviders } from "@/test/render";

import { LineList } from "./line-list";

function setup(value: string, kind: "ingredients" | "steps" = "ingredients") {
  const onChange = vi.fn<(text: string) => void>();
  renderWithProviders(<LineList kind={kind} value={value} onChange={onChange} language="he" />);
  const last = () => onChange.mock.calls.at(-1)?.[0];
  return { onChange, last };
}

describe("LineList", () => {
  it("edits one row and reports the whole text", async () => {
    const { last } = setup("2 ביצים\nמלח");
    const second = screen.getByLabelText("מצרך 2");
    await userEvent.type(second, " גס");
    expect(last()).toBe("2 ביצים\nמלח גס");
  });

  it("reports a row edited in place with its old and new text", async () => {
    const onRename = vi.fn();
    renderWithProviders(
      <LineList kind="steps" value="לערבב" onChange={() => {}} onRename={onRename} language="he" />,
    );
    await userEvent.type(screen.getByLabelText("שלב 1"), "!");
    expect(onRename).toHaveBeenLastCalledWith("לערבב", "לערבב!");
  });

  it("adds a row on Enter, focuses it, and removes an empty row on Backspace", async () => {
    const { last } = setup("קמח");
    await userEvent.type(screen.getByLabelText("מצרך 1"), "{Enter}");
    const added = screen.getByLabelText("מצרך 2");
    expect(added).toHaveFocus();
    await userEvent.type(added, "סוכר");
    expect(last()).toBe("קמח\nסוכר");

    await userEvent.clear(added);
    await userEvent.type(added, "{Backspace}");
    expect(screen.queryByLabelText("מצרך 2")).not.toBeInTheDocument();
    expect(screen.getByLabelText("מצרך 1")).toHaveFocus();
    expect(last()).toBe("קמח");
  });

  it("reorders with the arrow keys on the handle and announces the move", async () => {
    const { last } = setup("Mix:\none\ntwo", "steps");
    const handle = screen.getByRole("button", { name: "העברת שלב 2" });
    handle.focus();
    await userEvent.keyboard("{ArrowUp}");
    expect(last()).toBe("Mix:\ntwo\none");
    expect(screen.getByRole("status")).toHaveTextContent("הועבר למקום 2 מתוך 3");
    // The moved row keeps keyboard focus (it is now step 1).
    expect(screen.getByRole("button", { name: "העברת שלב 1" })).toHaveFocus();

    await userEvent.keyboard("{Home}");
    expect(last()).toBe("two\n\nMix:\none");
  });

  it("moves a row with Alt+Arrow from inside the field", async () => {
    const { last } = setup("a\nb\nc");
    screen.getByLabelText("מצרך 1").focus();
    await userEvent.keyboard("{Alt>}{ArrowDown}{/Alt}");
    expect(last()).toBe("b\na\nc");
    expect(screen.getByLabelText("מצרך 2")).toHaveFocus();
  });

  it("splits a multi-line paste into rows", () => {
    const { last } = setup("");
    fireEvent.paste(screen.getByLabelText("מצרך 1"), {
      clipboardData: { getData: () => "2 cups flour\n\nTopping:\n1 tsp sugar" },
    });
    expect(last()).toBe("2 cups flour\n\nTopping:\n1 tsp sugar");
    expect(screen.getByLabelText("שם הקבוצה")).toHaveValue("Topping");
    expect(screen.getByLabelText("מצרך 2")).toHaveFocus();
  });

  it("adds sections and deletes rows with the buttons", async () => {
    const { last } = setup("a\nb");
    await userEvent.click(screen.getByRole("button", { name: "הוספת קבוצה" }));
    await userEvent.type(screen.getByLabelText("שם הקבוצה"), "Sauce");
    await userEvent.click(screen.getByRole("button", { name: "הוספת מצרך" }));
    await userEvent.type(screen.getByLabelText("מצרך 3"), "c");
    expect(last()).toBe("a\nb\n\nSauce:\nc");

    await userEvent.click(screen.getByRole("button", { name: "מחיקת מצרך 1" }));
    expect(last()).toBe("b\n\nSauce:\nc");
  });
});
