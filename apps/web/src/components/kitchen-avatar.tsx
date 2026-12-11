import { AVATAR_PATHS, type DefaultAvatarKey, VIEW_BOX } from "@/generated/default-avatars";
import { cn } from "@/lib/utils";

/** One of the default drawings: a kitchen thing in a chef hat. Lines stay thin at any size. */
export function KitchenDrawing({
  avatar,
  className,
}: {
  avatar: DefaultAvatarKey;
  className?: string;
}) {
  const art = AVATAR_PATHS[avatar] ?? AVATAR_PATHS.pot;
  return (
    <svg
      viewBox={`0 0 ${VIEW_BOX} ${VIEW_BOX}`}
      fill="none"
      strokeWidth={1.25}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden
      focusable="false"
      className={cn("size-full", className)}
    >
      <g stroke="currentColor">
        {art.ink.map((d) => (
          <path key={d} d={d} vectorEffect="non-scaling-stroke" />
        ))}
      </g>
      <g className="text-accent" stroke="currentColor">
        {art.accent.map((d) => (
          <path key={d} d={d} vectorEffect="non-scaling-stroke" />
        ))}
      </g>
      <g fill="currentColor" stroke="none">
        {art.dots.map((d) => (
          <path key={d} d={d} />
        ))}
      </g>
    </svg>
  );
}
