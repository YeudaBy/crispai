import type { ComponentProps } from "react";

import { cn } from "@/lib/utils";

/** shadcn/ui Textarea, with the same frame as Input. */
function Textarea({ className, ...props }: ComponentProps<"textarea">) {
  return (
    <textarea
      data-slot="textarea"
      className={cn(
        "min-h-24 w-full rounded-card border border-input bg-card px-4 py-3 text-lg text-foreground transition-colors",
        "placeholder:text-muted-foreground hover:enabled:border-ink-muted focus-visible:border-primary",
        "aria-invalid:border-destructive disabled:cursor-not-allowed disabled:opacity-60",
        className,
      )}
      {...props}
    />
  );
}

export { Textarea };
