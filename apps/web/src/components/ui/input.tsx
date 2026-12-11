import type { ComponentProps } from "react";

import { cn } from "@/lib/utils";

/** shadcn/ui Input: a hairline that darkens on hover, red when invalid. */
function Input({ className, type, ...props }: ComponentProps<"input">) {
  return (
    <input
      type={type}
      data-slot="input"
      className={cn(
        "min-h-11 w-full min-w-0 rounded-card border border-input bg-card px-4 text-lg text-foreground transition-colors",
        "placeholder:text-muted-foreground hover:enabled:border-ink-muted focus-visible:border-primary",
        "aria-invalid:border-destructive disabled:cursor-not-allowed disabled:opacity-60",
        "file:me-3 file:min-h-9 file:cursor-pointer file:rounded-tile file:border-0 file:bg-secondary file:px-3 file:font-medium file:text-foreground",
        className,
      )}
      {...props}
    />
  );
}

export { Input };
