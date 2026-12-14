import Link from "next/link";
import { useTranslations } from "next-intl";

import { BrandMark } from "@/components/brand-mark";
import { cn } from "@/lib/utils";

/** The group picture of "What's cooking?": Crispi's logo on a warm circle. Decorative. */
export function GroupAvatar({ className }: { className?: string }) {
  return (
    <span
      aria-hidden="true"
      className={cn(
        "flex size-10 shrink-0 items-center justify-center rounded-full bg-accent-soft",
        className,
      )}
    >
      <BrandMark on="accent-soft" className="size-[62%]" />
    </span>
  );
}

/**
 * The chat's top bar, like a group chat's: the group picture, its name and who is in view. The
 * whole bar opens the group's details.
 */
export function GroupHeader({ scope }: { scope: "following" | "everyone" }) {
  const t = useTranslations("activity");
  return (
    <Link
      href={scope === "everyone" ? "/feed/info?tab=everyone" : "/feed/info"}
      className="flex min-h-14 items-center gap-3 border-b border-line bg-chat-bubble px-3 py-2 transition-colors outline-none hover:bg-surface-2 focus-visible:ring-2 focus-visible:ring-focus focus-visible:ring-inset"
    >
      <GroupAvatar />
      <span className="flex min-w-0 flex-col">
        <h1 dir="ltr" className="self-start text-lg leading-tight font-semibold">
          {t("groupName")}
        </h1>
        <span className="truncate text-sm text-ink-muted">
          {scope === "everyone" ? t("groupEveryone") : t("groupFollowing")}
        </span>
      </span>
    </Link>
  );
}
