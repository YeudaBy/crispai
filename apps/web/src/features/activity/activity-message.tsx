"use client";

import Image from "next/image";
import Link from "next/link";
import { useFormatter, useNow, useTranslations } from "next-intl";
import type { ReactNode } from "react";

import { ChefHatIcon, SoupIcon } from "@/components/icons";
import { UserAvatar } from "@/components/user-avatar";
import { recipePath } from "@/features/recipe/params";
import { Reactions } from "@/features/social/reactions";
import { textDirection } from "@/lib/direction";
import { imageSrc } from "@/lib/media";
import { cn } from "@/lib/utils";

import { type ActivityItem, CHAT_TIME_ZONE, type ChatRow, dayKey, nameColor } from "./chat";

/** What a reaction on each kind of message is about: the cooked post, the comment, the recipe. */
const REACTION_TARGET = {
  cooked: "cooked_post",
  commented: "comment",
  published: "recipe",
} as const satisfies Record<ActivityItem["kind"], string>;

/**
 * One post in the group chat, as a message bubble. Other people's sit on the start side under
 * their name and avatar, the viewer's own on the other side. The first bubble of a run from one
 * person has a tail; the rest of the run hangs under it. Each post is told in the person's own
 * voice ("I made yeast cake"), so the Hebrew needs no gendered verb.
 */
export function ChatMessage({
  item,
  own = false,
  first = true,
  last = true,
  compact = false,
  showAuthor = true,
  reactions,
}: {
  item: ActivityItem;
  own?: boolean;
  first?: boolean;
  last?: boolean;
  /** A shorter, wide photo, for the preview on the home page. */
  compact?: boolean;
  /** Show the avatar and name; a profile's own activity leaves them out. */
  showAuthor?: boolean;
  /** Show the emoji reactions under the message; `signedIn` says whether one can react. */
  reactions?: { signedIn: boolean } | undefined;
}) {
  const t = useTranslations("activity");
  const format = useFormatter();
  const { actor, recipe } = item;
  const href = recipePath(recipe);
  const name = actor?.display_name ?? t("someone");
  const dir = textDirection(recipe.language);
  const at = new Date(item.created_at);
  const title = (chunks: ReactNode) => (
    <Link
      href={href}
      lang={recipe.language}
      dir={dir}
      className="font-semibold text-ink hover:text-accent focus-visible:text-accent"
    >
      {chunks}
    </Link>
  );
  const photo =
    item.kind === "cooked" ? item.photo : item.kind === "published" ? recipe.cover : null;
  const fromSomeoneElse = item.kind !== "published" && actor?.id !== recipe.author.id;
  // The recipe leads every message as a quote, so the words need not name it. A published
  // recipe with a cover is the exception: the cover and its title say it.
  const quote = item.kind !== "published" || !photo;
  const words = item.kind === "cooked" ? (item.text ?? t("madeItNow")) : item.text;
  const showName = first && !own && showAuthor;

  return (
    <article
      aria-label={`${name}: ${recipe.title}`}
      className={cn(
        "flex items-start gap-2 motion-safe:animate-rise-in",
        own && "flex-row-reverse",
        last ? "pb-3" : "pb-0.5",
      )}
    >
      {own || !showAuthor ? null : first ? (
        <Avatar actor={actor} />
      ) : (
        <span aria-hidden className="w-8 shrink-0" />
      )}

      <div
        className={cn(
          "relative flex max-w-[min(80%,24rem)] min-w-[7rem] flex-col gap-1.5 rounded-2xl px-2.5 pt-1.5 pb-1 text-ink shadow-[0_1px_1px_rgb(0_0_0/0.08)]",
          own ? "bg-accent-soft" : "bg-chat-bubble",
          first && (own ? "rounded-se-none" : "rounded-ss-none"),
          // A photo sets the bubble's width and runs almost to its edge, as in a chat app.
          photo && "w-[min(19rem,72vw)] sm:w-80",
        )}
      >
        {first && <Tail own={own} />}

        {showName &&
          (actor ? (
            <Link
              href={`/@${actor.handle}`}
              className="-mb-1 self-start truncate text-sm font-semibold hover:opacity-80"
              style={{ color: nameColor(actor.id) }}
            >
              {actor.display_name}
            </Link>
          ) : (
            <span className="-mb-1 text-sm font-semibold text-ink-muted">{name}</span>
          ))}

        {quote && <RecipeQuote item={item} showFrom={fromSomeoneElse} />}

        {photo && (
          <Link
            href={href}
            tabIndex={-1}
            className={cn(
              "relative -mx-1.5 block w-[calc(100%+0.75rem)] overflow-hidden rounded-xl bg-surface-2",
              compact ? "aspect-[16/10]" : "aspect-[4/5]",
              !showName && !quote && "-mt-0.5",
            )}
          >
            <Image
              src={imageSrc(photo, "lg")!}
              alt={
                actor
                  ? t("photoAlt", { title: recipe.title, name: actor.display_name })
                  : t("photoAltSomeone", { title: recipe.title })
              }
              fill
              sizes="(min-width: 640px) 20rem, 72vw"
              className="object-cover transition-transform duration-500 ease-out hover:scale-[1.03] motion-reduce:transition-none"
            />
          </Link>
        )}

        {item.kind === "published" && (
          <p className="text-ink-soft">
            {quote
              ? t("publishedNew")
              : t.rich("published", { title: recipe.title, recipe: title })}
          </p>
        )}

        {words && (
          <p dir="auto" className="text-ink whitespace-pre-line [overflow-wrap:anywhere]">
            {words}
          </p>
        )}

        {reactions && (
          <Reactions
            targetType={REACTION_TARGET[item.kind]}
            targetId={item.target_id}
            initial={item.reactions}
            signedIn={reactions.signedIn}
            className="-mx-1"
          />
        )}

        <time
          dateTime={item.created_at}
          title={format.dateTime(at, {
            dateStyle: "full",
            timeStyle: "short",
            timeZone: CHAT_TIME_ZONE,
          })}
          className="-mt-1 self-end text-xs leading-5 text-ink-muted tabular-nums"
        >
          {format.dateTime(at, { hour: "2-digit", minute: "2-digit", timeZone: CHAT_TIME_ZONE })}
        </time>
      </div>
    </article>
  );
}

function Avatar({ actor }: { actor: ActivityItem["actor"] }) {
  if (!actor) {
    return (
      <span
        aria-hidden
        className="flex size-8 shrink-0 items-center justify-center rounded-full bg-chat-bubble text-ink-muted"
      >
        <ChefHatIcon size={18} />
      </span>
    );
  }
  return (
    <Link href={`/@${actor.handle}`} tabIndex={-1} aria-hidden className="shrink-0 rounded-full">
      <UserAvatar user={actor} face="small" className="size-8" />
    </Link>
  );
}

/** The little corner that points the first bubble of a run at its sender. */
function Tail({ own }: { own: boolean }) {
  return (
    <svg
      aria-hidden
      viewBox="0 0 8 13"
      className={cn(
        "absolute top-0 h-[13px] w-2",
        own
          ? "-end-[7px] text-accent-soft ltr:-scale-x-100"
          : "-start-[7px] text-chat-bubble rtl:-scale-x-100",
      )}
    >
      <path d="M0 0h8v13C7 8 4.5 3.5 0 0Z" fill="currentColor" />
    </svg>
  );
}

/** The recipe a message is about, quoted inside the bubble like a link preview. */
function RecipeQuote({ item, showFrom }: { item: ActivityItem; showFrom: boolean }) {
  const t = useTranslations("activity");
  const { recipe } = item;
  return (
    <Link
      href={recipePath(recipe)}
      tabIndex={-1}
      className="-mx-1 flex items-center gap-2.5 overflow-hidden rounded-lg border-s-[3px] border-accent bg-ink/[0.04] p-1.5 pe-3 transition-colors hover:bg-ink/[0.08]"
    >
      <span className="relative size-11 shrink-0 overflow-hidden rounded-md bg-surface-2">
        {recipe.cover ? (
          <Image
            src={imageSrc(recipe.cover, "thumb")!}
            alt=""
            fill
            sizes="44px"
            className="object-cover"
          />
        ) : (
          <span className="flex size-full items-center justify-center text-ink-muted/60">
            <SoupIcon size={20} stroke={1} />
          </span>
        )}
      </span>
      <span className="flex min-w-0 flex-col">
        <span
          lang={recipe.language}
          dir={textDirection(recipe.language)}
          className="truncate font-medium leading-snug text-ink"
        >
          {recipe.title}
        </span>
        {showFrom && (
          <span className="truncate text-sm text-ink-muted">
            {t("from", { name: recipe.author.display_name })}
          </span>
        )}
      </span>
    </Link>
  );
}

/** A day's divider in the chat: "today", "yesterday", the weekday, then the date. */
export function DayDivider({ at }: { at: Date }) {
  const t = useTranslations("activity");
  const format = useFormatter();
  const now = useNow({ updateInterval: 60 * 60_000 });
  const key = dayKey(at);
  const label =
    key === dayKey(now)
      ? t("today")
      : key === dayKey(new Date(now.getTime() - 86_400_000))
        ? t("yesterday")
        : now.getTime() - at.getTime() < 6 * 86_400_000
          ? format.dateTime(at, { weekday: "long", timeZone: CHAT_TIME_ZONE })
          : format.dateTime(at, {
              day: "numeric",
              month: "long",
              ...(dayKey(at).slice(0, 4) !== dayKey(now).slice(0, 4) && { year: "numeric" }),
              timeZone: CHAT_TIME_ZONE,
            });
  return (
    <div role="separator" aria-label={label} className="sticky top-2 z-10 flex justify-center py-2">
      <span className="rounded-full bg-chat-bubble px-3 py-1 text-xs font-medium text-ink-muted shadow-[0_1px_1px_rgb(0_0_0/0.08)]">
        {label}
      </span>
    </div>
  );
}

/** Rows from `chatRows`, rendered in order. */
export function ChatRows({
  rows,
  compact = false,
  showAuthor = true,
  reactions,
}: {
  rows: ChatRow[];
  compact?: boolean;
  showAuthor?: boolean;
  reactions?: { signedIn: boolean } | undefined;
}) {
  return rows.map((row) =>
    row.type === "day" ? (
      <li key={`day:${row.key}`}>
        <DayDivider at={row.at} />
      </li>
    ) : (
      <li key={row.item.id}>
        <ChatMessage
          item={row.item}
          own={row.own}
          first={row.first}
          last={row.last}
          compact={compact}
          showAuthor={showAuthor}
          reactions={reactions}
        />
      </li>
    ),
  );
}
