"use client";

import type { Schemas } from "@crispai/api-client";
import Image from "next/image";
import Link from "next/link";
import { useFormatter, useNow, useTranslations } from "next-intl";
import type { ReactNode } from "react";

import { ChefHatIcon, SoupIcon } from "@/components/icons";
import { UserAvatar } from "@/components/user-avatar";
import { recipePath } from "@/features/recipe/params";
import { textDirection } from "@/lib/direction";
import { imageSrc } from "@/lib/media";

export type ActivityItem = Schemas["ActivityItem"];

/**
 * One thing that happened, told as the person's own short post ("I made yeast cake"), so the
 * Hebrew needs no gendered verb. Cooked posts and new recipes lead with a big photo, like a photo
 * feed; comments are text first, with the recipe as a small card under them.
 */
export function ActivityCard({ item }: { item: ActivityItem }) {
  const t = useTranslations("activity");
  const format = useFormatter();
  const now = useNow({ updateInterval: 60_000 });
  const { actor, recipe } = item;
  const href = recipePath(recipe);
  const name = actor?.display_name ?? t("someone");
  const dir = textDirection(recipe.language);
  const title = (chunks: ReactNode) => (
    <Link
      href={href}
      lang={recipe.language}
      dir={dir}
      className="font-medium text-ink hover:text-accent focus-visible:text-accent"
    >
      {chunks}
    </Link>
  );
  const photo =
    item.kind === "cooked" ? item.photo : item.kind === "published" ? recipe.cover : null;
  const fromSomeoneElse = item.kind === "cooked" && actor?.id !== recipe.author.id;

  return (
    <article className="flex gap-3 py-5" aria-label={`${name}: ${recipe.title}`}>
      {actor ? (
        <Link
          href={`/@${actor.handle}`}
          tabIndex={-1}
          aria-hidden
          className="shrink-0 self-start rounded-full"
        >
          <UserAvatar user={actor} className="size-11" />
        </Link>
      ) : (
        <span
          aria-hidden
          className="flex size-11 shrink-0 items-center justify-center self-start rounded-full bg-surface-2 text-ink-muted"
        >
          <ChefHatIcon size={22} />
        </span>
      )}

      <div className="flex min-w-0 flex-1 flex-col gap-2">
        <header className="flex flex-col">
          <p className="flex min-w-0 items-baseline gap-2">
            {actor ? (
              <Link
                href={`/@${actor.handle}`}
                className="truncate font-semibold text-ink hover:text-accent"
              >
                {actor.display_name}
              </Link>
            ) : (
              <span className="truncate font-semibold text-ink">{name}</span>
            )}
            <span aria-hidden className="text-ink-muted">
              ·
            </span>
            <time dateTime={item.created_at} className="shrink-0 text-sm text-ink-muted">
              {format.relativeTime(new Date(item.created_at), now)}
            </time>
          </p>
          <p className="text-ink-soft">
            {t.rich(item.kind, { title: recipe.title, recipe: title })}
          </p>
        </header>

        {item.text && item.kind === "commented" ? (
          <blockquote
            dir="auto"
            className="border-s-2 border-accent ps-3 text-ink whitespace-pre-line"
          >
            {item.text}
          </blockquote>
        ) : item.text ? (
          <p dir="auto" className="text-ink whitespace-pre-line">
            {item.text}
          </p>
        ) : null}

        {photo ? (
          <Link
            href={href}
            tabIndex={-1}
            className="relative block aspect-[4/5] max-h-[34rem] w-full overflow-hidden rounded-card bg-surface-2 sm:aspect-[4/3]"
          >
            <Image
              src={imageSrc(photo, "lg")!}
              alt={
                actor
                  ? t("photoAlt", { title: recipe.title, name: actor.display_name })
                  : t("photoAltSomeone", { title: recipe.title })
              }
              fill
              sizes="(min-width: 768px) 36rem, 100vw"
              className="object-cover transition-transform duration-500 ease-out hover:scale-[1.02] motion-reduce:transition-none"
            />
          </Link>
        ) : (
          item.kind !== "published" && <RecipeChip item={item} />
        )}

        {fromSomeoneElse && (
          <p className="flex items-center gap-2 text-sm text-ink-muted">
            <UserAvatar user={recipe.author} face="small" className="size-6" />
            <Link href={`/@${recipe.author.handle}`} className="hover:text-ink">
              {t("from", { name: recipe.author.display_name })}
            </Link>
          </p>
        )}
      </div>
    </article>
  );
}

/** The recipe as a small card under a comment or a cooked post without a photo. */
function RecipeChip({ item }: { item: ActivityItem }) {
  const t = useTranslations("activity");
  const { recipe } = item;
  return (
    <Link
      href={recipePath(recipe)}
      className="flex items-center gap-3 rounded-card border border-line bg-surface p-2 pe-4 transition-colors hover:bg-surface-2"
    >
      <span className="relative size-14 shrink-0 overflow-hidden rounded-tile bg-surface-2">
        {recipe.cover ? (
          <Image
            src={imageSrc(recipe.cover, "thumb")!}
            alt=""
            fill
            sizes="56px"
            className="object-cover"
          />
        ) : (
          <span className="flex size-full items-center justify-center text-ink-muted/60">
            <SoupIcon size={24} stroke={1} />
          </span>
        )}
      </span>
      <span className="flex min-w-0 flex-col">
        <span
          lang={recipe.language}
          dir={textDirection(recipe.language)}
          className="truncate font-display text-lg leading-snug text-ink"
        >
          {recipe.title}
        </span>
        <span className="truncate text-sm text-ink-muted">
          {t("from", { name: recipe.author.display_name })}
        </span>
      </span>
    </Link>
  );
}
