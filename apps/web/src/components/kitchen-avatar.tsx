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

type AvatarUser = {
  display_name: string;
  avatar_url?: string | null;
  default_avatar?: DefaultAvatarKey | null;
};

/**
 * A person's picture: their photo if they uploaded one, otherwise their kitchen drawing. Decorative,
 * because the name always sits next to it.
 */
export function UserAvatar({ user, className }: { user: AvatarUser; className?: string }) {
  return (
    <span
      aria-hidden
      className={cn(
        "inline-flex shrink-0 items-center justify-center overflow-hidden rounded-full bg-surface-2 text-ink",
        className,
      )}
    >
      {user.avatar_url ? (
        // eslint-disable-next-line @next/next/no-img-element -- already resized by the API
        <img src={user.avatar_url} alt="" className="size-full object-cover" />
      ) : (
        <KitchenDrawing avatar={user.default_avatar ?? "pot"} />
      )}
    </span>
  );
}
