"use client";

import { useId } from "react";

import { Slider } from "@/components/ui/slider";
import { useDuration } from "@/lib/use-duration";
import { cn } from "@/lib/utils";

/**
 * Stops a cook would pick: fine steps for short times, coarser ones for long rests and
 * overnight rises. The slider moves between stops, so the scale is even to the eye.
 */
export const MINUTE_STOPS = [
  0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 60, 75, 90, 105, 120, 150, 180, 210, 240, 300, 360, 480,
  600, 720, 960, 1440, 2880,
] as const;

/** The stops, plus `value` in its place when it is not one of them (a time typed long ago). */
export function stopsWith(value: number): number[] {
  const stops: number[] = [...MINUTE_STOPS];
  if (value > 0 && !stops.includes(value)) stops.push(value);
  return stops.sort((a, b) => a - b);
}

/**
 * A time in minutes picked by dragging or with the arrow keys, read out as people say it
 * ("שעה ו-15 דק׳"). The first stop is "none" and gives 0.
 */
export function MinutesSlider({
  label,
  noneLabel,
  value,
  onChange,
  className,
}: {
  label: string;
  noneLabel: string;
  value: number;
  onChange: (minutes: number) => void;
  className?: string;
}) {
  const id = useId();
  const duration = useDuration();
  const stops = stopsWith(value);
  const index = Math.max(0, stops.indexOf(value));
  const text = value > 0 ? duration.minutes(value) : noneLabel;
  return (
    <div className={cn("flex min-w-0 flex-col gap-1", className)}>
      <div className="flex items-baseline justify-between gap-2">
        <span id={id} className="font-medium">
          {label}
        </span>
        <span className={cn("tabular-nums", value > 0 ? "text-ink" : "text-ink-muted")}>
          {text}
        </span>
      </div>
      <Slider
        min={0}
        max={stops.length - 1}
        step={1}
        value={[index]}
        onValueChange={([i]) => onChange(stops[i ?? 0] ?? 0)}
        thumbLabel={label}
        thumbValueText={text}
        aria-labelledby={id}
        className="px-3"
      />
    </div>
  );
}
