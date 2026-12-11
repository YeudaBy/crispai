"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import Image from "next/image";
import Link from "next/link";
import { useFormatter, useTranslations } from "next-intl";
import { useState } from "react";

import { ClockIcon, SoupIcon } from "@/components/icons";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { recipePath } from "@/features/recipe/params";
import { browserApi } from "@/lib/api/browser";
import { useDuration } from "@/lib/use-duration";
import { imageSrc } from "@/lib/media";

type Item = Schemas["ShoppingItemOut"];
type Recipe = Schemas["RecipeDocument"];

/**
 * The item's name as a button that opens a small card about the recipe it came from: photo,
 * title, author, time, when it was added, and a link. The recipe loads the first time it opens;
 * if it is gone or private, the card still shows the saved title.
 */
export function ItemSource({ item, children }: { item: Item; children: React.ReactNode }) {
  const t = useTranslations("shopping");
  const tc = useTranslations("card");
  const duration = useDuration();
  const format = useFormatter();
  const [recipe, setRecipe] = useState<Recipe | null | undefined>(undefined);

  async function load(open: boolean) {
    if (!open || recipe !== undefined || !item.recipe_id) return;
    try {
      setRecipe(
        unwrap(
          await browserApi.GET("/v1/recipes/{recipe_id}", {
            params: { path: { recipe_id: item.recipe_id } },
          }),
        ),
      );
    } catch {
      setRecipe(null);
    }
  }

  const title = recipe?.title ?? item.recipe_title ?? "";
  const href = recipe ? recipePath(recipe) : `/r/${item.recipe_id}`;
  const minutes = recipe?.times.total_minutes;

  return (
    <Popover modal onOpenChange={load}>
      <PopoverTrigger
        aria-label={t("aboutItem", { item: item.text })}
        className="flex min-h-11 min-w-0 flex-1 cursor-pointer items-center rounded-tile py-2 text-start outline-none focus-visible:ring-2 focus-visible:ring-focus"
      >
        {children}
      </PopoverTrigger>
      <PopoverContent
        scrim
        className="z-50 flex flex-col gap-3 border-line bg-surface shadow-2xl shadow-black/30"
      >
        <p className="text-xs font-medium text-ink-muted">{t("fromRecipe")}</p>
        <div className="flex items-center gap-3">
          <div className="relative size-14 shrink-0 overflow-hidden rounded-tile bg-surface-2">
            {recipe === undefined ? (
              <div className="size-full animate-pulse bg-line motion-reduce:animate-none" />
            ) : recipe?.cover?.url ? (
              <Image
                src={imageSrc(recipe.cover, "thumb")!}
                alt=""
                fill
                sizes="56px"
                className="object-cover"
              />
            ) : (
              <div className="flex size-full items-center justify-center text-ink-muted/60">
                <SoupIcon size={26} stroke={1} />
              </div>
            )}
          </div>
          <div className="flex min-w-0 flex-1 flex-col gap-0.5">
            <p className="line-clamp-2 font-medium leading-snug" dir="auto">
              {title}
            </p>
            {recipe && (
              <p className="flex flex-wrap gap-x-2 text-sm text-ink-muted">
                <span className="truncate">{tc("by", { name: recipe.author.display_name })}</span>
                {minutes ? (
                  <span className="inline-flex items-center gap-1 tabular-nums">
                    <ClockIcon size={14} /> {duration.minutes(minutes)}
                  </span>
                ) : null}
              </p>
            )}
          </div>
        </div>
        <p className="text-sm text-ink-muted">
          {t("addedOn", {
            date: format.dateTime(new Date(item.created_at), { day: "numeric", month: "long" }),
          })}
        </p>
        <Link
          href={href}
          className="inline-flex min-h-11 items-center justify-center gap-1 rounded-card bg-primary px-4 font-medium text-primary-foreground transition-colors hover:bg-primary/90"
        >
          {t("openRecipe")}
        </Link>
      </PopoverContent>
    </Popover>
  );
}
