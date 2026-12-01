import { describe, expect, it } from "vitest";

import { fromLines, itemNumbers, moveLine, newLine, toLines } from "./lines";

const shape = (text: string) => toLines(text).map(({ kind, text }) => ({ kind, text }));

describe("line list model", () => {
  it("turns text into rows, skipping blank lines", () => {
    expect(shape("2 eggs\n\n  For the sauce:  \n1 cup cream\n")).toEqual([
      { kind: "item", text: "2 eggs" },
      { kind: "section", text: "For the sauce" },
      { kind: "item", text: "1 cup cream" },
    ]);
  });

  it("round-trips the editor text format", () => {
    const text = "Heat the oil.\nAdd the eggs.\n\nTo serve:\nSprinkle with parsley.";
    expect(fromLines(toLines(text))).toBe(text);
    const leading = "לבצק:\n2 כוסות קמח\n\nלמלית:\nגבינה";
    expect(fromLines(toLines(leading))).toBe(leading);
  });

  it("leaves empty rows out of the text and flattens line breaks", () => {
    const lines = [
      newLine("item", "salt"),
      newLine("item", "   "),
      newLine("section", ""),
      newLine("section", "Sauce::"),
      newLine("item", "mix\n  well"),
    ];
    expect(fromLines(lines)).toBe("salt\n\nSauce:\nmix well");
  });

  it("moves rows and clamps the target", () => {
    expect(moveLine(["a", "b", "c"], 0, 2)).toEqual(["b", "c", "a"]);
    expect(moveLine(["a", "b", "c"], 2, -5)).toEqual(["c", "a", "b"]);
    const same = ["a", "b"];
    expect(moveLine(same, 1, 9)).toBe(same);
  });

  it("numbers items only", () => {
    const lines = toLines("a\nSauce:\nb\nc");
    expect([...itemNumbers(lines).values()]).toEqual([1, 2, 3]);
    expect(itemNumbers(lines).has(lines[1]!.id)).toBe(false);
  });
});
