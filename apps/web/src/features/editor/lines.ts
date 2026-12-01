/**
 * Line-list model for the per-line ingredient and step editor.
 *
 * The editor form stores ingredients and steps as text (see `model.ts`). The list view edits
 * the same text one row at a time: it turns the text into rows, and every change turns the rows
 * back into text. Empty rows stay in the list (the user is about to type) but are left out of the
 * text, so the saved document never gets blank lines.
 */
import { isSectionHeader } from "./model";

export type LineKind = "item" | "section";

export interface Line {
  /** Stable key for React and for drag and focus handling. Not sent to the API. */
  id: string;
  kind: LineKind;
  text: string;
}

let counter = 0;
export const lineId = () => `l${(counter++).toString(36)}`;

export const newLine = (kind: LineKind, text = ""): Line => ({ id: lineId(), kind, text });

/** Text → rows. Blank lines are separators only. */
export function toLines(text: string): Line[] {
  const lines: Line[] = [];
  for (const raw of text.split("\n")) {
    const line = raw.trim();
    if (!line) continue;
    const header = isSectionHeader(line);
    lines.push(header ? newLine("section", header) : newLine("item", line));
  }
  return lines;
}

/** Rows → text, in the format `toForm` produces (a blank line before each later section). */
export function fromLines(lines: Line[]): string {
  const out: string[] = [];
  for (const line of lines) {
    const text = line.text.replace(/\s*\n\s*/g, " ").trim();
    if (!text) continue;
    if (line.kind === "section") {
      if (out.length) out.push("");
      out.push(`${text.replace(/:+$/, "").trim()}:`);
    } else {
      out.push(text);
    }
  }
  return out.join("\n");
}

/** Move the row at `from` to index `to` (clamped). Returns the same array when nothing moves. */
export function moveLine<T>(lines: T[], from: number, to: number): T[] {
  const target = Math.max(0, Math.min(lines.length - 1, to));
  if (from === target || from < 0 || from >= lines.length) return lines;
  const next = [...lines];
  const [moved] = next.splice(from, 1);
  if (moved !== undefined) next.splice(target, 0, moved);
  return next;
}

/** 1-based number of each item row, counting items only (sections are not numbered). */
export function itemNumbers(lines: Line[]): Map<string, number> {
  const numbers = new Map<string, number>();
  let n = 0;
  for (const line of lines) if (line.kind === "item") numbers.set(line.id, ++n);
  return numbers;
}
