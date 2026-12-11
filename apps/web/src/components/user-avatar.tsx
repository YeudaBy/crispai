import { type FaceSize, KitchenDrawing } from "@/components/kitchen-avatar";
import type { DefaultAvatarKey } from "@/generated/default-avatars";
import { cn } from "@/lib/utils";

type AvatarUser = {
  display_name: string;
  avatar_url?: string | null;
  default_avatar?: DefaultAvatarKey | null;
};

/**
 * A person's picture: their photo if they uploaded one, otherwise their kitchen drawing. Decorative,
 * because the name always sits next to it. Pass `face="small"` for avatars under about 40px, so the
 * drawing's face stays visible.
 */
export function UserAvatar({
  user,
  face = "large",
  className,
}: {
  user: AvatarUser;
  face?: FaceSize;
  className?: string;
}) {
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
        <KitchenDrawing avatar={user.default_avatar ?? "pot"} face={face} />
      )}
    </span>
  );
}
