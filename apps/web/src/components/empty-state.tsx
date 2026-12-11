import type { ReactNode } from "react";

import { EMPTY_STATE_ART, EMPTY_STATE_SIZE, type EmptyStateKey } from "@/generated/empty-states";
import { cn } from "@/lib/utils";

/** A fine-line kitchen drawing for an empty screen. Follows the theme's ink and accent. */
export function EmptyArt({ art, className }: { art: EmptyStateKey; className?: string }) {
  const { ink, accent } = EMPTY_STATE_ART[art];
  return (
    <svg
      viewBox={`0 0 ${EMPTY_STATE_SIZE.width} ${EMPTY_STATE_SIZE.height}`}
      fill="none"
      strokeWidth={1.25}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden
      focusable="false"
      className={cn("h-auto text-ink", className)}
    >
      <g stroke="currentColor">
        {ink.map((p, i) => (
          <path key={i} d={p.d} transform={p.transform} vectorEffect="non-scaling-stroke" />
        ))}
      </g>
      <g className="text-accent" stroke="currentColor">
        {accent.map((p, i) => (
          <path key={i} d={p.d} transform={p.transform} vectorEffect="non-scaling-stroke" />
        ))}
      </g>
    </svg>
  );
}

/** What a list shows when it has nothing in it yet: a drawing, a short title and a line of help. */
export function EmptyState({
  art,
  title,
  body,
  action,
  compact = false,
  className,
}: {
  art: EmptyStateKey;
  title: string;
  body?: ReactNode;
  action?: ReactNode;
  /** Smaller, for empty sections inside a page (comments). */
  compact?: boolean;
  className?: string;
}) {
  return (
    <div
      className={cn(
        "flex flex-col items-center gap-2 text-center",
        compact ? "py-4" : "py-10",
        className,
      )}
    >
      <EmptyArt art={art} className={compact ? "w-28" : "w-40 sm:w-48"} />
      <p className={cn("font-medium", compact ? "text-base" : "text-lg")}>{title}</p>
      {body && <p className="max-w-sm text-balance text-ink-muted">{body}</p>}
      {action && <div className="mt-2">{action}</div>}
    </div>
  );
}
