"use client";

import { Slider as SliderPrimitive } from "radix-ui";
import type { ComponentProps } from "react";

import { cn } from "@/lib/utils";

/**
 * shadcn/ui Slider. Follows the app's direction (RTL: the minimum sits at the inline start). The
 * thumb draws at 24 px but answers to a 44 px area.
 */
function Slider({
  className,
  thumbLabel,
  thumbValueText,
  ...props
}: ComponentProps<typeof SliderPrimitive.Root> & {
  /** Accessible name of the (single) thumb. */
  thumbLabel: string;
  /** What the value means, read out instead of the bare number. */
  thumbValueText?: string | undefined;
}) {
  return (
    <SliderPrimitive.Root
      data-slot="slider"
      className={cn(
        "relative flex min-h-11 w-full touch-none items-center select-none data-[disabled]:opacity-50",
        className,
      )}
      {...props}
    >
      <SliderPrimitive.Track className="relative h-1.5 w-full grow overflow-hidden rounded-full bg-secondary">
        <SliderPrimitive.Range className="absolute h-full bg-primary" />
      </SliderPrimitive.Track>
      <SliderPrimitive.Thumb
        aria-label={thumbLabel}
        aria-valuetext={thumbValueText}
        className="relative block size-6 cursor-grab rounded-full border-2 border-primary bg-background shadow-sm transition-[box-shadow] outline-none before:absolute before:-inset-2.5 before:content-[''] hover:ring-4 hover:ring-ring/20 focus-visible:ring-4 focus-visible:ring-ring/40 active:cursor-grabbing"
      />
    </SliderPrimitive.Root>
  );
}

export { Slider };
