import type { ComponentProps } from "react";

import { ChevronDownIcon } from "@/components/icons";
import { cn } from "@/lib/utils";

/**
 * shadcn/ui NativeSelect: the browser's own select (best on phones, and it needs no JavaScript)
 * in the same frame as Input, with a chevron at the end of the line in either direction.
 */
function NativeSelect({ className, ...props }: ComponentProps<"select">) {
  return (
    <span data-slot="native-select-wrapper" className="relative block w-full">
      <select
        data-slot="native-select"
        className={cn(
          "min-h-11 w-full cursor-pointer appearance-none rounded-card border border-input bg-card ps-3 pe-10 text-base text-foreground transition-colors",
          "hover:enabled:border-ink-muted focus-visible:border-primary",
          "aria-invalid:border-destructive disabled:cursor-not-allowed disabled:opacity-60",
          className,
        )}
        {...props}
      />
      <ChevronDownIcon
        aria-hidden
        size={16}
        className="pointer-events-none absolute end-3.5 top-1/2 -translate-y-1/2 text-muted-foreground"
      />
    </span>
  );
}

export { NativeSelect };
