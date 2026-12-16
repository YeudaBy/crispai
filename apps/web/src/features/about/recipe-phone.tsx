import Image from "next/image";
import { useTranslations } from "next-intl";

import {
  BackIcon,
  BookmarkIcon,
  DotsIcon,
  ForkIcon,
  HeartFilledIcon,
  StarFilledIcon,
} from "@/components/icons";
import { cn } from "@/lib/utils";

type Fact = { value: string; label: string };
type Line = { qty: string; name: string };

/**
 * A still of a recipe page inside a phone, for the landing page's hero: the photo with the sheet
 * sliding over it, the facts bar and the first few ingredients. It is drawn with the site's own
 * tokens, so it follows the visitor's light or dark theme like the real page does.
 */
export function RecipePhone({ className }: { className?: string }) {
  const t = useTranslations("about.recipePhone");
  const tags = t.raw("tags") as string[];
  const facts = t.raw("facts") as Fact[];
  const lines = t.raw("lines") as Line[];

  return (
    <figure
      aria-label={t("label")}
      className={cn(
        "relative h-[38.75rem] w-[18.75rem] shrink-0 overflow-hidden rounded-[2.875rem] border-8 border-[#141414] bg-bg text-ink shadow-[0_30px_60px_-20px_rgb(0_0_0/0.45)]",
        className,
      )}
    >
      <div className="relative h-48">
        <Image
          src="/landing/shakshuka.webp"
          alt={t("photoAlt")}
          fill
          sizes="300px"
          className="object-cover object-[35%_50%]"
        />
        <div
          aria-hidden
          className="absolute inset-x-3.5 top-3.5 flex justify-between text-[#171615]"
        >
          <span className="grid size-8 place-items-center rounded-full bg-white/90">
            <BackIcon size={18} />
          </span>
          <span className="grid size-8 place-items-center rounded-full bg-white/90">
            <DotsIcon size={18} />
          </span>
        </div>
      </div>

      <div className="relative -mt-6 flex flex-col gap-2.5 rounded-t-[1.375rem] bg-bg px-4 pt-4 pb-24">
        <ul className="flex gap-1.5 text-[0.6875rem]">
          {tags.map((tag) => (
            <li key={tag} className="rounded-full bg-surface-2 px-2.5 py-0.5">
              {tag}
            </li>
          ))}
        </ul>
        <p className="text-[1.375rem] leading-tight font-semibold tracking-tight">{t("title")}</p>
        <div className="flex items-center gap-2 text-xs">
          <span
            aria-hidden
            className="grid size-6 place-items-center rounded-full bg-accent-soft font-semibold text-accent"
          >
            {t("author").charAt(0)}
          </span>
          <span className="font-medium">{t("author")}</span>
          <span className="ms-auto inline-flex items-center gap-1 rounded-full bg-surface-2 px-2 py-0.5">
            <StarFilledIcon size={12} className="text-[#e0a526]" />
            {t("rating")} <span className="text-ink-muted">{t("ratings")}</span>
          </span>
        </div>
        <div aria-hidden className="grid grid-cols-4 gap-1.5 text-xs">
          <span className="flex h-10 items-center justify-center gap-1 rounded-[0.625rem] bg-accent-soft text-accent">
            <HeartFilledIcon size={16} />
            {t("likes")}
          </span>
          <span className="flex h-10 items-center justify-center gap-1 rounded-[0.625rem] bg-surface-2">
            <BookmarkIcon size={16} />
            {t("saves")}
          </span>
          <span className="grid h-10 place-items-center rounded-[0.625rem] bg-surface-2">
            <ForkIcon size={16} />
          </span>
          <span className="grid h-10 place-items-center rounded-[0.625rem] bg-surface-2">
            <DotsIcon size={16} />
          </span>
        </div>
        <dl className="grid grid-cols-3 rounded-[0.875rem] border border-line bg-surface py-2.5 text-center text-[0.6875rem] text-ink-muted">
          {facts.map((fact, i) => (
            <div
              key={fact.label}
              className={cn("flex flex-col-reverse", i === 1 && "border-x border-line")}
            >
              <dt>{fact.label}</dt>
              <dd className="text-[0.9375rem] font-semibold text-ink">{fact.value}</dd>
            </div>
          ))}
        </dl>
        <div
          aria-hidden
          className="grid grid-cols-2 rounded-full bg-surface-2 p-0.5 text-center text-xs"
        >
          <span className="rounded-full bg-surface py-1.5 font-medium">{t("tabIngredients")}</span>
          <span className="py-1.5 text-ink-muted">{t("tabSteps")}</span>
        </div>
        <ul className="flex flex-col text-[0.8125rem]">
          {lines.map((line, i) => (
            <li
              key={line.name}
              className="flex items-center gap-2.5 border-b border-line py-1.5 last:border-b-0"
            >
              <span
                aria-hidden
                className={cn(
                  "rounded-full",
                  i === 0 ? "size-4 bg-fresh" : "size-3.5 border-[1.5px] border-ink-muted",
                )}
              />
              <span>
                <b className="font-semibold">{line.qty}</b> {line.name}
              </span>
            </li>
          ))}
        </ul>
      </div>

      <div className="absolute inset-x-0 bottom-0 border-t border-line bg-bg px-3.5 pt-3 pb-4">
        <div className="grid h-11 place-items-center rounded-xl bg-accent text-[0.9375rem] font-medium text-accent-ink">
          {t("start")}
        </div>
      </div>
    </figure>
  );
}
