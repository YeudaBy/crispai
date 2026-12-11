import { useTranslations } from "next-intl";

import { cn } from "@/lib/utils";

const SIZES = { sm: "size-10", md: "size-16", lg: "size-24" } as const;

/**
 * Loading: thin lines of steam rise in a loop above a dish that changes every 1.6 s (a pot, a
 * loaf, a cookie, a slice of cake, a pan). Drawn in the current text colour, so it follows the
 * theme. With reduced motion it is a still pot with still steam. See docs/motion.md#loading.
 */
export function SteamLoader({
  size = "md",
  label,
  showLabel = false,
  className,
}: {
  size?: keyof typeof SIZES;
  /** What is loading, read by screen readers (and shown with showLabel). */
  label?: string;
  showLabel?: boolean;
  className?: string;
}) {
  const t = useTranslations("ui");
  const text = label ?? t("loading");
  return (
    <div
      role="status"
      aria-live="polite"
      className={cn("flex flex-col items-center gap-3 text-ink-muted", className)}
    >
      <svg
        viewBox="0 0 64 64"
        aria-hidden
        className={cn("steam-loader", SIZES[size])}
        fill="none"
        stroke="currentColor"
        strokeWidth={1.4}
        strokeLinecap="round"
        strokeLinejoin="round"
      >
        <g className="text-accent">
          <path data-steam="" d="M24 27c-3-3.5 3-5.5 0-9s3-5.5 0-9" />
          <path data-steam="" d="M32 25c-3-3.5 3-5.5 0-9s3-5.5 0-9" />
          <path data-steam="" d="M40 27c-3-3.5 3-5.5 0-9s3-5.5 0-9" />
        </g>
        {/* Pot */}
        <g data-dish="">
          <path d="M12 35h40" />
          <path d="M16 35v13a7 7 0 0 0 7 7h18a7 7 0 0 0 7-7V35" />
          <path d="M16 39h-4M48 39h4" />
        </g>
        {/* Loaf */}
        <g data-dish="">
          <path d="M13 54V45a10 10 0 0 1 10-10h18a10 10 0 0 1 10 10v9z" />
          <path d="M24 40l3 5M32 39l3 5M40 40l3 5" />
        </g>
        {/* Cookie */}
        <g data-dish="">
          <circle cx="32" cy="45" r="11" />
          <path d="M27 41h.01M36 40h.01M34 48h.01M28 49h.01M38 45h.01" strokeWidth={2.4} />
        </g>
        {/* Slice of cake */}
        <g data-dish="">
          <path d="M14 54V43l34-8v19z" />
          <path d="M14 48.5l34-6.5" />
          <circle cx="43" cy="32" r="2.2" />
        </g>
        {/* Pan */}
        <g data-dish="">
          <path d="M10 43h32" />
          <path d="M12 43a14 9 0 0 0 28 0" />
          <path d="M42 43h13" />
        </g>
      </svg>
      <span className={showLabel ? "text-sm" : "sr-only"}>{text}</span>
    </div>
  );
}
