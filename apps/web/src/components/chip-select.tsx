"use client";

import { CheckIcon } from "@/components/icons";
import { hasTaxonomyIcon, TaxonomyIcon } from "@/components/taxonomy-icon";
import { cn } from "@/lib/utils";

/**
 * Multi-select toggle chips: a group of pill buttons with `aria-pressed`. A picked chip shows a
 * check and the brand's soft fill, so the state never rests on color alone. With `name`, hidden
 * inputs carry the picks so a plain form submits them like checkboxes would. With `withIcons`,
 * an option whose value has a taxonomy drawing (a dietary flag, say) shows it until picked.
 */
export function ChipSelect({
  legend,
  options,
  value,
  onChange,
  max,
  name,
  withIcons = false,
  className,
  legendClassName,
}: {
  legend: string;
  options: readonly { value: string; label: string }[];
  value: readonly string[];
  onChange: (value: string[]) => void;
  /** At most this many can be picked; the rest are disabled until one is unpicked. */
  max?: number;
  name?: string;
  withIcons?: boolean;
  className?: string;
  legendClassName?: string;
}) {
  return (
    <fieldset className={cn("flex flex-wrap gap-2", className)}>
      <legend className={cn("mb-2 font-medium", legendClassName)}>{legend}</legend>
      {options.map((o) => {
        const pressed = value.includes(o.value);
        const full = max !== undefined && !pressed && value.length >= max;
        return (
          <button
            key={o.value}
            type="button"
            aria-pressed={pressed}
            disabled={full}
            onClick={() =>
              onChange(pressed ? value.filter((v) => v !== o.value) : [...value, o.value])
            }
            className={cn(
              "inline-flex min-h-11 cursor-pointer items-center gap-1.5 rounded-full border border-input px-4 text-base text-ink-soft transition-colors outline-none select-none",
              "hover:enabled:border-ink-muted hover:enabled:text-foreground focus-visible:ring-2 focus-visible:ring-ring",
              "aria-pressed:border-primary aria-pressed:bg-accent-soft aria-pressed:text-foreground aria-pressed:hover:enabled:border-primary",
              "disabled:cursor-not-allowed disabled:opacity-50",
            )}
          >
            {pressed ? (
              <CheckIcon size={16} className="-ms-1 text-primary" />
            ) : withIcons && hasTaxonomyIcon(o.value) ? (
              <TaxonomyIcon name={o.value} className="-ms-1.5 size-6" />
            ) : null}
            {o.label}
          </button>
        );
      })}
      {name ? value.map((v) => <input key={v} type="hidden" name={name} value={v} />) : null}
    </fieldset>
  );
}
