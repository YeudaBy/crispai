"use client";

import { RadioGroup as RadioGroupPrimitive } from "radix-ui";
import { useId, useState } from "react";

import { ChefHatIcon } from "@/components/icons";
import { hasTaxonomyIcon, TaxonomyIcon } from "@/components/taxonomy-icon";
import { cn } from "@/lib/utils";

import { hueStyle } from "./category-hue";

/** Radix does not allow an empty item value, so "any" stands for "no filter" inside the group. */
const ANY = "__any";

/**
 * Categories as a row of icon tiles that scrolls sideways, like the category row in food
 * ordering apps. It is a radio group: arrow keys move between tiles (in the page's direction)
 * and the focused tile scrolls into view. A hidden input carries the slug for the GET form.
 */
export function CategoryRow({
  name,
  label,
  anyLabel,
  options,
  defaultValue,
  className,
}: {
  name: string;
  label: string;
  anyLabel: string;
  options: readonly { value: string; label: string }[];
  defaultValue: string;
  className?: string;
}) {
  const id = useId();
  const [value, setValue] = useState(defaultValue || ANY);
  const tiles = [{ value: ANY, label: anyLabel }, ...options];
  return (
    <div className={cn("flex min-w-0 flex-col gap-2", className)}>
      <span id={id} className="text-sm font-medium">
        {label}
      </span>
      <input type="hidden" name={name} value={value === ANY ? "" : value} />
      <RadioGroupPrimitive.Root
        aria-labelledby={id}
        value={value}
        onValueChange={setValue}
        loop={false}
        className="-mx-3 flex snap-x scroll-px-3 gap-1 overflow-x-auto px-3 pb-1 [scrollbar-width:none] sm:-mx-4 sm:scroll-px-4 sm:px-4 [&::-webkit-scrollbar]:hidden"
      >
        {tiles.map((tile) => {
          const icon = tile.value === ANY ? "all" : tile.value;
          return (
            <RadioGroupPrimitive.Item
              key={tile.value}
              value={tile.value}
              onFocus={(e) =>
                e.currentTarget.scrollIntoView({ block: "nearest", inline: "nearest" })
              }
              className="group flex w-[4.75rem] shrink-0 snap-start cursor-pointer flex-col items-center gap-1.5 rounded-tile py-1 outline-none"
            >
              <span
                style={hueStyle(icon)}
                className="hue-tile grid size-14 place-items-center rounded-[1.25rem] transition-colors group-focus-visible:ring-2 group-focus-visible:ring-ring group-data-[state=checked]:hue-tile-on group-data-[state=checked]:shadow-md motion-reduce:transition-none"
              >
                {hasTaxonomyIcon(icon) ? (
                  <TaxonomyIcon name={icon} className="size-7" />
                ) : (
                  <ChefHatIcon size={26} />
                )}
              </span>
              <span className="line-clamp-2 text-center text-xs leading-tight text-muted-foreground group-data-[state=checked]:font-medium group-data-[state=checked]:text-foreground">
                {tile.label}
              </span>
            </RadioGroupPrimitive.Item>
          );
        })}
      </RadioGroupPrimitive.Root>
    </div>
  );
}
