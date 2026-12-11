import { KitchenDrawing } from "@/components/kitchen-avatar";
import type { DefaultAvatarKey } from "@/generated/default-avatars";
import { cn } from "@/lib/utils";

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
