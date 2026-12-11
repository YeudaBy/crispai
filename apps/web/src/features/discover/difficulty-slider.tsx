"use client";

import { useId, useState } from "react";

import { Slider } from "@/components/ui/slider";
import { cn } from "@/lib/utils";

/**
 * Difficulty as a four-stop slider: any, then easy → hard. A hidden input carries the value so
 * the search form submits it like a select (empty for "any").
 */
export function DifficultySlider({
  name,
  label,
  stops,
  defaultValue,
  className,
}: {
  name: string;
  label: string;
  /** The first stop is "any" and its value is empty. */
  stops: readonly { value: string; label: string }[];
  defaultValue: string;
  className?: string;
}) {
  const id = useId();
  const [index, setIndex] = useState(
    Math.max(
      0,
      stops.findIndex((s) => s.value === defaultValue),
    ),
  );
  const current = stops[index] ?? stops[0];
  return (
    <div className={cn("flex min-w-0 flex-col gap-1", className)}>
      <div className="flex items-baseline justify-between gap-2">
        <span id={id} className="text-sm font-medium">
          {label}
        </span>
        <span className="text-sm text-muted-foreground" aria-hidden>
          {current?.label}
        </span>
      </div>
      <input type="hidden" name={name} value={current?.value ?? ""} />
      <Slider
        min={0}
        max={stops.length - 1}
        step={1}
        value={[index]}
        onValueChange={([v]) => setIndex(v ?? 0)}
        thumbLabel={label}
        thumbValueText={current?.label}
        aria-labelledby={id}
        className="px-3"
      />
      <div className="flex justify-between px-1 text-xs text-muted-foreground" aria-hidden>
        {stops.map((s, i) => (
          <span
            key={s.value || "any"}
            onClick={() => setIndex(i)}
            className={cn("cursor-pointer", i === index && "font-medium text-foreground")}
          >
            {s.label}
          </span>
        ))}
      </div>
    </div>
  );
}
