import Link from "next/link";
import { useTranslations } from "next-intl";
import type { ReactNode } from "react";

import {
  BackIcon,
  ChefHatIcon,
  CommentIcon,
  EyeIcon,
  NewRecipeIcon,
  SearchIcon,
  UserIcon,
} from "@/components/icons";
import { cn } from "@/lib/utils";

import type { ActivityVisibility } from "../settings/activity-visibility";
import { GroupAvatar } from "./chat-group";

const card = "flex flex-col gap-3 rounded-card border border-line bg-surface p-5";

/**
 * The details of "What's cooking?", the way a chat app shows a group's details: its picture and
 * name, a few quick actions, what the chat is, how to show up in it, whose messages to see, and
 * who sees you. `visibility` is the signed-in viewer's choice; null when signed out.
 */
export function GroupInfo({
  scope,
  visibility,
}: {
  scope: "following" | "everyone";
  visibility: ActivityVisibility | null;
}) {
  const t = useTranslations("activity");
  const tSettings = useTranslations("settings");
  const signedIn = visibility !== null;
  const back = scope === "everyone" ? "/feed?tab=everyone" : "/feed";

  return (
    <div className="mx-auto flex w-full max-w-xl flex-col gap-5">
      <Link
        href={back}
        className="flex min-h-11 items-center gap-1.5 self-start font-medium text-ink-muted transition-colors hover:text-ink"
      >
        <BackIcon className="ltr:-scale-x-100" /> {t("backToChat")}
      </Link>

      <header className="flex flex-col items-center gap-2 text-center">
        <GroupAvatar className="size-28" />
        <h1 dir="ltr" className="font-display text-3xl font-semibold tracking-tight">
          {t("groupName")}
        </h1>
        <p className="text-ink-muted">{t("groupKind")}</p>
      </header>

      <nav aria-label={t("groupInfo")}>
        <ul className="flex justify-center gap-3">
          <Action href="/new" icon={<NewRecipeIcon size={22} />} label={t("actionNew")} />
          <Action href="/search" icon={<SearchIcon size={22} />} label={t("actionSearch")} />
          {signedIn ? (
            <Action
              href="/settings#activity"
              icon={<EyeIcon size={22} />}
              label={t("actionVisibility")}
            />
          ) : (
            <Action
              href="/login?next=/feed/info"
              icon={<UserIcon size={22} />}
              label={t("actionSignIn")}
            />
          )}
        </ul>
      </nav>

      <section aria-labelledby="info-about" className={card}>
        <h2 id="info-about" className="font-medium">
          {t("aboutTitle")}
        </h2>
        <p className="text-ink-soft">{t("aboutBody")}</p>
      </section>

      <section aria-labelledby="info-join" className={card}>
        <h2 id="info-join" className="font-medium">
          {t("joinTitle")}
        </h2>
        <ul className="flex flex-col gap-3">
          <Way icon={<ChefHatIcon />}>{t("joinCooked")}</Way>
          <Way icon={<NewRecipeIcon />}>{t("joinPublish")}</Way>
          <Way icon={<CommentIcon />}>{t("joinComment")}</Way>
        </ul>
      </section>

      <section aria-labelledby="info-show" className={card}>
        <h2 id="info-show" className="font-medium">
          {t("showTitle")}
        </h2>
        {signedIn ? (
          <ul className="flex flex-col gap-2">
            <Choice
              href="/feed"
              current={scope === "following"}
              label={t("showFollowing")}
              hint={t("showFollowingHint")}
            />
            <Choice
              href="/feed?tab=everyone"
              current={scope === "everyone"}
              label={t("showEveryone")}
              hint={t("showEveryoneHint")}
            />
          </ul>
        ) : (
          <p className="text-ink-soft">
            {t.rich("signInForFollowing", {
              link: (chunks) => (
                <Link
                  href="/login?next=/feed/info"
                  className="font-medium text-accent hover:text-ink"
                >
                  {chunks}
                </Link>
              ),
            })}
          </p>
        )}
      </section>

      {signedIn && (
        <section aria-labelledby="info-visibility" className={card}>
          <h2 id="info-visibility" className="font-medium">
            {t("visibilityTitle")}
          </h2>
          <p className="text-ink-soft">
            {t("visibilityNow", {
              value: tSettings(`visibility.${visibility}`),
            })}
          </p>
          <Link
            href="/settings#activity"
            className="flex min-h-11 items-center self-start font-medium text-accent transition-colors hover:text-ink"
          >
            {t("visibilityChange")}
          </Link>
        </section>
      )}
    </div>
  );
}

/** A round quick action under the group's name. */
function Action({ href, icon, label }: { href: string; icon: ReactNode; label: string }) {
  return (
    <li>
      <Link
        href={href}
        className="group flex w-24 flex-col items-center gap-1.5 rounded-card py-1 text-sm text-ink-soft outline-none focus-visible:ring-2 focus-visible:ring-focus"
      >
        <span className="flex size-12 items-center justify-center rounded-full border border-line bg-surface text-accent transition-colors group-hover:bg-surface-2">
          {icon}
        </span>
        {label}
      </Link>
    </li>
  );
}

/** One way to show up in the chat. */
function Way({ icon, children }: { icon: ReactNode; children: ReactNode }) {
  return (
    <li className="flex items-start gap-3">
      <span className="flex size-9 shrink-0 items-center justify-center rounded-full bg-accent-soft text-accent">
        {icon}
      </span>
      <span className="pt-1.5 text-ink-soft">{children}</span>
    </li>
  );
}

/** Whose messages the chat shows. Picking one opens the chat with it. */
function Choice({
  href,
  current,
  label,
  hint,
}: {
  href: string;
  current: boolean;
  label: string;
  hint: string;
}) {
  return (
    <li>
      <Link
        href={href}
        aria-current={current ? "true" : undefined}
        className={cn(
          "flex min-h-11 items-start gap-3 rounded-card border border-line px-4 py-3 transition-colors outline-none hover:bg-surface-2 focus-visible:ring-2 focus-visible:ring-focus",
          current && "border-primary bg-accent-soft hover:bg-accent-soft",
        )}
      >
        <span
          aria-hidden="true"
          className={cn(
            "mt-1 flex size-4 shrink-0 items-center justify-center rounded-full border border-line-strong",
            current && "border-accent",
          )}
        >
          {current && <span className="size-2 rounded-full bg-accent" />}
        </span>
        <span className="flex flex-col gap-0.5">
          <span className="font-medium">{label}</span>
          <span className="text-sm text-ink-muted">{hint}</span>
        </span>
      </Link>
    </li>
  );
}
