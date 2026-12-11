"use client";

import {
  type ClipboardEvent,
  type KeyboardEvent,
  type PointerEvent,
  type ReactNode,
  useEffect,
  useId,
  useRef,
  useState,
} from "react";
import { useTranslations } from "next-intl";

import { CloseIcon, GripIcon, PlusIcon } from "@/components/icons";

import { fromLines, itemNumbers, type Line, moveLine, newLine, toLines } from "./lines";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";

type Part = "input" | "handle";

const iconButton =
  "inline-flex size-11 shrink-0 items-center justify-center rounded-full text-lg text-ink-muted hover:bg-surface-2";
const addButton =
  "inline-flex min-h-11 items-center justify-center gap-2 rounded-card border border-line px-4 font-medium";

/**
 * Edits ingredient or step text one row at a time, with drag (pointer or touch) and keyboard
 * reordering. The text in `value` is read once on mount; after that this list owns the rows and
 * reports every change as text through `onChange`.
 */
export function LineList({
  kind,
  value,
  onChange,
  language,
  annotate,
  onRename,
}: {
  kind: "ingredients" | "steps";
  value: string;
  onChange: (text: string) => void;
  language: "he" | "en";
  /** Extra content under an item row (parse warnings, detected timers). */
  annotate?: (line: Line, name: string) => ReactNode;
  /** Called when an item row's text is edited in place, with its text before and after. */
  onRename?: ((from: string, to: string) => void) | undefined;
}) {
  const t = useTranslations("editor");
  const hintId = useId();
  const [lines, setLines] = useState<Line[]>(() => {
    const initial = toLines(value);
    return initial.length ? initial : [newLine("item")];
  });
  const [dragging, setDragging] = useState<string | null>(null);
  const [announcement, setAnnouncement] = useState("");
  const elements = useRef(new Map<string, HTMLElement>());
  const focusNext = useRef<{ id: string; part: Part; caret?: "end" } | null>(null);
  const dragged = useRef<string | null>(null);

  useEffect(() => {
    const target = focusNext.current;
    if (!target) return;
    focusNext.current = null;
    const el = elements.current.get(`${target.part}:${target.id}`);
    el?.focus();
    if (
      target.caret === "end" &&
      (el instanceof HTMLInputElement || el instanceof HTMLTextAreaElement)
    ) {
      el.setSelectionRange(el.value.length, el.value.length);
    }
  }, [lines]);

  const numbers = itemNumbers(lines);
  const nameOf = (line: Line) =>
    line.kind === "section"
      ? line.text || t("sectionTitle")
      : t(kind === "steps" ? "stepN" : "ingredientN", { n: numbers.get(line.id) ?? 0 });

  function commit(next: Line[]) {
    const before = fromLines(lines);
    setLines(next);
    const after = fromLines(next);
    if (after !== before) onChange(after);
  }

  function setText(id: string, text: string) {
    const line = lines.find((l) => l.id === id);
    if (line?.kind === "item" && onRename && line.text.trim() !== text.trim()) {
      onRename(line.text.trim(), text.trim());
    }
    commit(lines.map((l) => (l.id === id ? { ...l, text } : l)));
  }

  function insertAfter(index: number, added: Line[]) {
    const next = [...lines];
    next.splice(index + 1, 0, ...added);
    const last = added.at(-1);
    if (last) focusNext.current = { id: last.id, part: "input", caret: "end" };
    commit(next);
  }

  function remove(index: number) {
    const next = lines.filter((_, i) => i !== index);
    const neighbour = next[Math.max(0, index - 1)];
    const kept = next.length ? next : [newLine("item")];
    focusNext.current = { id: neighbour?.id ?? kept[0]!.id, part: "input", caret: "end" };
    commit(kept);
  }

  function move(index: number, to: number, part: Part) {
    const next = moveLine(lines, index, to);
    if (next === lines) return;
    const line = lines[index]!;
    focusNext.current = { id: line.id, part };
    commit(next);
    setAnnouncement(
      t("moved", { name: nameOf(line), position: next.indexOf(line) + 1, total: next.length }),
    );
  }

  function onRowKeyDown(event: KeyboardEvent<HTMLElement>, index: number) {
    const line = lines[index]!;
    if (event.nativeEvent.isComposing) return;
    if (event.altKey && (event.key === "ArrowUp" || event.key === "ArrowDown")) {
      event.preventDefault();
      move(index, index + (event.key === "ArrowUp" ? -1 : 1), "input");
    } else if (event.key === "Enter" && !event.shiftKey) {
      event.preventDefault();
      insertAfter(index, [newLine("item")]);
    } else if (event.key === "Backspace" && line.text === "" && lines.length > 1) {
      event.preventDefault();
      remove(index);
    }
  }

  function onPaste(event: ClipboardEvent<HTMLElement>, index: number) {
    const text = event.clipboardData.getData("text/plain");
    if (!text.includes("\n")) return;
    event.preventDefault();
    const pasted = toLines(text);
    if (!pasted.length) return;
    if (lines[index]!.text.trim() === "") {
      const next = [...lines];
      next.splice(index, 1, ...pasted);
      focusNext.current = { id: pasted.at(-1)!.id, part: "input", caret: "end" };
      commit(next);
    } else {
      insertAfter(index, pasted);
    }
  }

  function onHandleKeyDown(event: KeyboardEvent<HTMLButtonElement>, index: number) {
    if (event.key === "ArrowUp" || event.key === "ArrowDown") {
      event.preventDefault();
      move(index, index + (event.key === "ArrowUp" ? -1 : 1), "handle");
    } else if (event.key === "Home" || event.key === "End") {
      event.preventDefault();
      move(index, event.key === "Home" ? 0 : lines.length - 1, "handle");
    }
  }

  function onPointerDown(event: PointerEvent<HTMLButtonElement>, id: string) {
    if (event.button !== 0) return;
    // Stop the browser from starting a text selection while the row is dragged.
    event.preventDefault();
    event.currentTarget.setPointerCapture(event.pointerId);
    dragged.current = id;
    setDragging(id);
  }

  function onPointerMove(event: PointerEvent<HTMLButtonElement>) {
    const id = dragged.current;
    if (!id) return;
    const from = lines.findIndex((l) => l.id === id);
    // Move past a neighbour once the pointer crosses its middle, so rows don't flicker.
    for (let i = 0; i < lines.length; i++) {
      if (i === from) continue;
      const rect = elements.current.get(`row:${lines[i]!.id}`)?.getBoundingClientRect();
      if (!rect) continue;
      const middle = rect.top + rect.height / 2;
      const crossed = i < from ? event.clientY < middle : event.clientY > middle;
      const inside = event.clientY >= rect.top && event.clientY <= rect.bottom;
      if (inside && crossed) {
        move(from, i, "handle");
        return;
      }
    }
  }

  function endDrag() {
    dragged.current = null;
    setDragging(null);
  }

  const ref = (key: string) => (el: HTMLElement | null) => {
    if (el) elements.current.set(key, el);
    else elements.current.delete(key);
  };
  const dir = language === "en" ? "ltr" : "rtl";
  const multiline = kind === "steps";

  return (
    <div className="flex flex-col gap-3">
      <p id={hintId} className="sr-only">
        {t("moveHint")}
      </p>
      <ol className="flex flex-col gap-2" lang={language} dir={dir}>
        {lines.map((line, index) => {
          const name = nameOf(line);
          const field = {
            ref: ref(`input:${line.id}`),
            "aria-label": line.kind === "section" ? t("sectionTitle") : name,
            value: line.text,
            dir,
            onKeyDown: (e: KeyboardEvent<HTMLElement>) => onRowKeyDown(e, index),
            onPaste: (e: ClipboardEvent<HTMLElement>) => onPaste(e, index),
          };
          return (
            <li
              key={line.id}
              ref={ref(`row:${line.id}`)}
              data-dragging={dragging === line.id || undefined}
              className={`flex items-start gap-1 rounded-xl data-dragging:bg-surface-2 data-dragging:shadow-md ${
                line.kind === "section" && index > 0 ? "mt-3" : ""
              }`}
            >
              <button
                type="button"
                ref={ref(`handle:${line.id}`)}
                aria-label={t("moveLine", { name })}
                aria-describedby={hintId}
                className={`${iconButton} cursor-grab touch-none select-none active:cursor-grabbing`}
                onKeyDown={(e) => onHandleKeyDown(e, index)}
                onPointerDown={(e) => onPointerDown(e, line.id)}
                onPointerMove={onPointerMove}
                onPointerUp={endDrag}
                onPointerCancel={endDrag}
              >
                <GripIcon size={20} />
              </button>
              <div className="flex min-w-0 flex-1 flex-col gap-1">
                {line.kind === "section" ? (
                  <Input
                    {...field}
                    className="min-h-11 w-full px-3 text-base font-medium"
                    placeholder={t("sectionPlaceholder")}
                    maxLength={60}
                    onChange={(e) => setText(line.id, e.target.value)}
                  />
                ) : (
                  <div className="flex items-start gap-2">
                    <span
                      aria-hidden
                      className="min-w-6 content-center pt-2.5 text-end text-sm font-medium text-ink-muted tabular-nums"
                    >
                      {multiline ? `${numbers.get(line.id)}.` : "•"}
                    </span>
                    {multiline ? (
                      <Textarea
                        {...field}
                        rows={1}
                        maxLength={2000}
                        className="field-sizing-content min-h-11 w-full resize-none px-3 py-2 text-base leading-relaxed"
                        onChange={(e) => setText(line.id, e.target.value)}
                      />
                    ) : (
                      <Input
                        {...field}
                        maxLength={300}
                        className="min-h-11 w-full px-3 text-base font-medium"
                        onChange={(e) => setText(line.id, e.target.value)}
                      />
                    )}
                  </div>
                )}
                {line.kind === "item" && annotate?.(line, nameOf(line))}
              </div>
              <button
                type="button"
                aria-label={t("removeLine", { name })}
                className={`${iconButton} hover:text-danger`}
                onClick={() => remove(index)}
              >
                <CloseIcon size={20} />
              </button>
            </li>
          );
        })}
      </ol>
      <div className="flex flex-wrap gap-2">
        <button
          type="button"
          className={addButton}
          onClick={() => insertAfter(lines.length - 1, [newLine("item")])}
        >
          <PlusIcon size={18} />
          {t(kind === "steps" ? "addStep" : "addIngredient")}
        </button>
        <button
          type="button"
          className={addButton}
          onClick={() => insertAfter(lines.length - 1, [newLine("section")])}
        >
          <PlusIcon size={18} />
          {t("addSection")}
        </button>
      </div>
      <p role="status" aria-live="polite" className="sr-only">
        {announcement}
      </p>
    </div>
  );
}
