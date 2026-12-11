"use client";

import { Popover as PopoverPrimitive } from "radix-ui";
import type { ComponentProps } from "react";

import { cn } from "@/lib/utils";

/** shadcn/ui Popover (Radix): a small panel anchored to its trigger. */
function Popover(props: ComponentProps<typeof PopoverPrimitive.Root>) {
  return <PopoverPrimitive.Root data-slot="popover" {...props} />;
}

function PopoverTrigger(props: ComponentProps<typeof PopoverPrimitive.Trigger>) {
  return <PopoverPrimitive.Trigger data-slot="popover-trigger" {...props} />;
}

/**
 * `scrim` dims the rest of the page while the panel is open, for a panel that should hold the
 * eye (pair it with a modal Popover so a tap on the dimmed page only closes it).
 */
function PopoverContent({
  className,
  align = "start",
  sideOffset = 6,
  scrim = false,
  ...props
}: ComponentProps<typeof PopoverPrimitive.Content> & { scrim?: boolean }) {
  return (
    <>
      {scrim && (
        // A portal of its own: Radix's portal takes a single child, and this one also opens
        // and closes with the panel.
        <PopoverPrimitive.Portal>
          <div
            aria-hidden
            data-slot="popover-scrim"
            className="fixed inset-0 z-50 bg-black/25 animate-in fade-in-0 dark:bg-black/45 motion-reduce:animate-none"
          />
        </PopoverPrimitive.Portal>
      )}
      <PopoverPrimitive.Portal>
        <PopoverPrimitive.Content
          data-slot="popover-content"
          align={align}
          sideOffset={sideOffset}
          collisionPadding={12}
          className={cn(
            "z-50 w-72 max-w-[calc(100vw-1.5rem)] origin-(--radix-popover-content-transform-origin) rounded-card border border-border bg-popover p-3 text-popover-foreground shadow-lg outline-none",
            "data-[state=open]:animate-in data-[state=closed]:animate-out data-[state=closed]:fade-out-0 data-[state=open]:fade-in-0 data-[state=closed]:zoom-out-95 data-[state=open]:zoom-in-95",
            className,
          )}
          {...props}
        />
      </PopoverPrimitive.Portal>
    </>
  );
}

export { Popover, PopoverContent, PopoverTrigger };
