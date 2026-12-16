import Image from "next/image";
import Link from "next/link";
import { useTranslations } from "next-intl";
import type { ComponentType, ReactNode } from "react";

import {
  AndroidIcon,
  ArrowNarrowIcon,
  CartIcon,
  CheckIcon,
  ClockIcon,
  ForkIcon,
  HandIcon,
  LanguageIcon,
  PantryIcon,
  PrinterIcon,
  RulerIcon,
  SunMoonIcon,
  TextLargerIcon,
  WifiOffIcon,
} from "@/components/icons";
import { hasTaxonomyIcon, TaxonomyIcon } from "@/components/taxonomy-icon";
import { Button } from "@/components/ui/button";
import { Wordmark } from "@/components/wordmark";
import { hueStyle } from "@/features/discover/category-hue";
import { landingPath } from "@/features/landing/landing";
import { appHref } from "@/lib/hosts";
import { cn } from "@/lib/utils";

import { CookDemo } from "./cook-demo";
import { RecipePhone } from "./recipe-phone";
import { ServingsDemo } from "./servings-demo";

export type AboutCategory = { id: string; slug: string; name: string };

const container = "mx-auto w-full max-w-6xl px-5 sm:px-8";
const display = "text-balance font-semibold tracking-tight";
const h2 = cn(display, "text-[clamp(1.8rem,3.6vw,2.625rem)] leading-[1.1]");
/** How many categories the strip shows; the rest are a tap away on "all recipes". */
const MAX_CATEGORIES = 8;

/*
 * The photos are CC0 (Unsplash via Wikimedia Commons): "Shakshuka (Unsplash).jpg",
 * "Fresh Tomato Sauce (Unsplash).jpg", "Hummus dish on a plate.jpg", "Aldyth Moyla 2016
 * (Unsplash).jpg", "Challah bread on a pan.jpg" and "Challah - November 2024 - Sarah Stierch 02.jpg".
 */

/**
 * The project's front door (the landing host's root, or /about when there is none). It opens on a
 * full-width food photo with the page's sheet sliding over it, like a recipe page, and a recipe
 * page in a phone standing across the two. Then come the categories, the four things you do here
 * (write, scale, cook, share) with small working pieces of the real app, the extras, the Android
 * beta and a last call to sign up.
 */
export function AboutPage({
  categories,
  signedIn,
}: {
  categories: readonly AboutCategory[];
  signedIn: boolean;
}) {
  return (
    <div className="flex min-h-dvh flex-col">
      <main id="content" className="relative flex-1">
        <Hero />
        {/* On wide screens the phone stands across the photo and the sheet. */}
        <div className="pointer-events-none absolute top-28 z-30 hidden end-[max(2rem,calc(50%-34rem))] lg:block">
          <RecipePhone className="pointer-events-auto" />
        </div>

        <div className="relative z-10 -mt-10 rounded-t-[1.75rem] bg-bg shadow-[0_-6px_20px_rgb(0_0_0/0.12)]">
          <div className="flex justify-center pt-9 lg:hidden">
            <RecipePhone />
          </div>
          <Browse categories={categories} />

          <div id="how" className={container}>
            <Feature n={1} id="write" visual={<EditorSketch />} />
            <Feature
              n={2}
              id="scale"
              flip
              visual={
                <div className="rounded-[1.75rem] border border-line bg-surface p-5 sm:p-7">
                  <ServingsDemo />
                </div>
              }
            />
          </div>

          <CookBand />

          <div className={container}>
            <Feature n={4} id="share" flip visual={<FeedSketch />} />
            <More />
            <AndroidBand />
          </div>

          <Closing signedIn={signedIn} />
        </div>
      </main>
      <Footer />
    </div>
  );
}

function Hero() {
  const t = useTranslations("about");
  return (
    <section
      aria-labelledby="hero"
      className="relative isolate overflow-hidden bg-[#141414] text-white lg:min-h-[45rem]"
    >
      <Image
        src="/landing/shakshuka.webp"
        alt=""
        fill
        priority
        sizes="100vw"
        className="-z-10 object-cover object-[30%_55%]"
      />
      <div aria-hidden className="absolute inset-0 -z-10 bg-black/40" />

      <header className={cn(container, "flex h-[4.75rem] items-center gap-2")}>
        <Link
          href={appHref("/")}
          dir="ltr"
          aria-label={t("nav.home")}
          className="-ms-1 flex min-h-11 items-center rounded-card px-1 [--wordmark-hat:#e8704f] [--wordmark-leaf:#a9c77a]"
        >
          <Wordmark className="w-28" />
        </Link>
        <nav aria-label={t("nav.label")} className="ms-auto flex items-center gap-1 lg:ms-7">
          {(
            [
              ["#categories", "recipes"],
              ["#how", "how"],
              ["#android", "android"],
            ] as const
          ).map(([href, key]) => (
            <a
              key={key}
              href={href}
              className="hidden min-h-11 items-center rounded-card px-3 text-white/85 hover:text-white md:inline-flex"
            >
              {t(`nav.${key}`)}
            </a>
          ))}
        </nav>
        <Link
          href={appHref("/")}
          className="inline-flex min-h-11 items-center rounded-full bg-[#fbfbfa] px-5 font-medium text-[#171615] hover:bg-white lg:ms-auto"
        >
          {t("nav.openSite")}
        </Link>
      </header>

      <div className={cn(container, "pt-14 pb-28 sm:pt-20 lg:pt-28 lg:pb-40")}>
        <div className="flex max-w-xl animate-rise-in flex-col items-start gap-5">
          <h1 id="hero" className={cn(display, "text-[clamp(2.4rem,6vw,3.75rem)] leading-[1.04]")}>
            {t("hero.title")}
          </h1>
          <p className="max-w-lg text-pretty text-lg leading-relaxed text-white/90 sm:text-[1.1875rem]">
            {t("hero.lede")}
          </p>
          <div className="mt-2 flex flex-wrap gap-3">
            <Link
              href={appHref("/")}
              className="inline-flex min-h-12 items-center gap-2 rounded-xl bg-[#e8704f] px-6 font-semibold text-[#0a0a0a] transition-colors hover:bg-[#ee8667]"
            >
              {t("hero.ctaStart")}
              <ArrowNarrowIcon size={18} className="rtl:-scale-x-100" />
            </Link>
            <Link
              href={appHref("/beta")}
              className="inline-flex min-h-12 items-center gap-2 rounded-xl border border-white/40 bg-white/10 px-6 font-medium backdrop-blur-sm transition-colors hover:bg-white/20"
            >
              <AndroidIcon size={20} className="text-[#a9c77a]" />
              {t("hero.ctaAndroid")}
            </Link>
          </div>
        </div>
      </div>
    </section>
  );
}

function Browse({ categories }: { categories: readonly AboutCategory[] }) {
  const t = useTranslations("about.browse");
  if (!categories.length) return null;
  return (
    <section
      id="categories"
      aria-labelledby="browse"
      className={cn(container, "scroll-mt-4 pt-12 pb-14")}
    >
      <div className="lg:pe-[24rem]">
        <div className="mb-5 flex items-baseline gap-4">
          <h2 id="browse" className={cn(display, "text-2xl sm:text-[1.625rem]")}>
            {t("title")}
          </h2>
          <Link
            href={appHref("/recipes")}
            className="ms-auto inline-flex min-h-11 items-center font-medium text-accent hover:text-ink"
          >
            {t("all")}
          </Link>
        </div>
        <ul aria-label={t("label")} className="grid grid-cols-2 gap-2.5 sm:grid-cols-4">
          {categories.slice(0, MAX_CATEGORIES).map((c) => (
            <li key={c.id}>
              <Link
                href={appHref(landingPath("category", c.slug))}
                className="group flex min-h-24 flex-col items-start justify-between gap-3 rounded-2xl border border-line bg-surface p-3.5 outline-none transition duration-200 hover:-translate-y-0.5 hover:border-line-strong focus-visible:ring-2 focus-visible:ring-focus sm:min-h-26 sm:p-4"
              >
                <span
                  style={hueStyle(c.slug)}
                  className="grid size-11 place-items-center rounded-xl hue-tile"
                >
                  {hasTaxonomyIcon(c.slug) ? (
                    <TaxonomyIcon
                      name={c.slug}
                      className="size-7 transition-transform duration-300 ease-out group-hover:-rotate-6"
                    />
                  ) : null}
                </span>
                <span className="font-medium">{c.name}</span>
              </Link>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}

function Feature({
  n,
  id,
  flip = false,
  visual,
}: {
  n: number;
  id: "write" | "scale" | "share";
  flip?: boolean;
  visual: ReactNode;
}) {
  const t = useTranslations(`about.${id}`);
  return (
    <section
      aria-labelledby={id}
      className="grid items-center gap-11 border-t border-line py-18 first:border-t-0 sm:py-24 lg:grid-cols-2 lg:gap-20"
    >
      <div className="flex flex-col gap-4">
        <Step n={n}>{t("kicker")}</Step>
        <h2 id={id} className={h2}>
          {t("title")}
        </h2>
        <p className="max-w-lg text-pretty text-lg leading-relaxed text-ink-soft">{t("body")}</p>
      </div>
      <div className={cn(flip && "lg:-order-1")}>{visual}</div>
    </section>
  );
}

function Step({ n, children }: { n: number; children: ReactNode }) {
  return (
    <p className="flex items-center gap-2.5 text-sm font-medium text-accent">
      <span
        aria-hidden
        className="grid size-7.5 place-items-center rounded-full bg-accent-soft text-[0.8125rem] tabular-nums"
      >
        {n}
      </span>
      {children}
    </p>
  );
}

/** A note pasted from the phone, and the editor's ingredient line split into its parts. */
function EditorSketch() {
  const t = useTranslations("about.write");
  const parts = ["quantity", "unit", "name", "note"] as const;
  const notes = t.raw("notes") as string[];
  return (
    <figure aria-label={t("demoLabel")} className="rounded-[1.75rem] bg-surface-2 p-5 sm:p-7">
      {/* A paper note: the same yellow in both themes, like the real thing. */}
      <div className="w-[78%] -rotate-2 rounded-xl bg-[#fff6d8] px-4.5 py-4 text-sm leading-relaxed text-[#3f3c39] shadow-[0_10px_24px_-14px_rgb(0_0_0/0.35)]">
        <p className="mb-1 text-xs text-[#7a6a3a]">{t("notesTitle")}</p>
        {notes.map((line) => (
          <p key={line}>{line}</p>
        ))}
      </div>
      <div className="relative -mt-2.5 ms-auto flex flex-col gap-3 rounded-[1.125rem] border border-line bg-surface p-4.5 shadow-[0_20px_40px_-24px_rgb(0_0_0/0.3)] sm:w-[92%]">
        <div className="flex justify-between text-[0.8125rem]">
          <span className="text-ink-muted">{t("ingredients")}</span>
          <span className="inline-flex items-center gap-1 text-fresh">
            <CheckIcon size={15} />
            {t("saved")}
          </span>
        </div>
        <dl className="grid grid-cols-4 gap-1.5 text-center">
          {parts.map((part) => (
            <div key={part} className="flex flex-col gap-1">
              <dt className="text-xs text-ink-muted">{t(`parts.${part}`)}</dt>
              <dd
                className={cn(
                  "rounded-full px-1 py-1.5 text-sm",
                  part === "quantity"
                    ? "bg-accent-soft font-semibold text-accent"
                    : "bg-surface-2 text-ink",
                  part === "name" && "font-medium",
                )}
              >
                {t(`values.${part}`)}
              </dd>
            </div>
          ))}
        </dl>
        <p className="border-t border-line pt-3 text-sm text-ink-soft">
          {t("stepBefore")}
          <mark className="rounded bg-accent-soft px-1 text-accent">{t("stepTime")}</mark>
          {t("stepAfter")}
        </p>
        <span className="inline-flex min-h-9 items-center gap-1.5 self-start rounded-full border-[1.5px] border-dashed border-accent px-3.5 text-sm text-accent">
          <ClockIcon size={16} />
          {t("suggestion")}
        </span>
      </div>
    </figure>
  );
}

const COOK_POINTS: { key: string; icon: ComponentType<{ size?: number }> }[] = [
  { key: "timers", icon: ClockIcon },
  { key: "hands", icon: HandIcon },
  { key: "text", icon: TextLargerIcon },
  { key: "themes", icon: SunMoonIcon },
];

/** Cooking mode's dark theme as a full-width band, with the working demo over a photo. */
function CookBand() {
  const t = useTranslations("about.cook");
  const timers = t.raw("trayTimers") as { label: string; time: string }[];
  return (
    <section aria-labelledby="cook" data-cook-theme="dark" className="bg-bg text-ink">
      <div
        className={cn(
          container,
          "grid items-center gap-12 py-20 sm:py-28 lg:grid-cols-2 lg:gap-20",
        )}
      >
        <div className="flex flex-col gap-4">
          <Step n={3}>{t("kicker")}</Step>
          <h2 id="cook" className={h2}>
            {t("title")}
          </h2>
          <p className="max-w-lg text-pretty text-lg leading-relaxed text-ink-soft">{t("body")}</p>
          <dl className="mt-4 grid gap-x-8 gap-y-6 sm:grid-cols-2">
            {COOK_POINTS.map(({ key, icon: Icon }) => (
              <div key={key} className="flex gap-3.5">
                <span className="grid size-10.5 shrink-0 place-items-center rounded-xl bg-surface-2 text-accent">
                  <Icon size={21} />
                </span>
                <div className="flex flex-col gap-1">
                  <dt className="font-semibold">{t(`points.${key}.title`)}</dt>
                  <dd className="text-pretty text-[0.9375rem] text-ink-muted">
                    {t(`points.${key}.body`)}
                  </dd>
                </div>
              </div>
            ))}
          </dl>
        </div>

        <div className="relative isolate flex min-h-[36rem] items-center justify-center overflow-hidden rounded-[1.75rem] px-4 py-10 sm:min-h-[42rem]">
          <Image
            src="/landing/tomato-sauce.webp"
            alt=""
            fill
            sizes="(min-width: 1024px) 34rem, 100vw"
            className="-z-10 object-cover"
          />
          <div className="w-full max-w-[19rem] rounded-[2.5rem] border-8 border-[#141414] shadow-[0_30px_60px_-20px_rgb(0_0_0/0.6)]">
            <CookDemo theme="dark" className="max-w-none rounded-[2rem]" />
          </div>
          <ul
            aria-label={t("trayLabel")}
            className="absolute end-5 bottom-6 hidden flex-col gap-2 sm:flex"
          >
            {timers.map((timer, i) => (
              <li
                key={timer.label}
                className="flex items-center gap-3 rounded-2xl border border-line bg-surface/90 px-4 py-2.5 text-sm backdrop-blur-sm"
              >
                <span
                  aria-hidden
                  className={cn("size-2 rounded-full", i === 0 ? "bg-accent" : "bg-[#8fae5e]")}
                />
                {timer.label}
                <b className="ms-2.5 text-[1.375rem] font-semibold tabular-nums">{timer.time}</b>
              </li>
            ))}
          </ul>
        </div>
      </div>
    </section>
  );
}

/** A bit of "what's cooking": a cooked post with reactions, a new recipe, and a fork. */
function FeedSketch() {
  const t = useTranslations("about.share");
  const reactions = [
    ["❤️", 9],
    ["😋", 4],
  ] as const;
  return (
    <figure
      aria-label={t("demoLabel")}
      className="flex flex-col gap-3 rounded-[1.75rem] bg-surface-2 p-4 sm:p-5.5"
    >
      <div className="flex items-end gap-2.5">
        <span
          aria-hidden
          className="grid size-8.5 shrink-0 place-items-center rounded-full bg-fresh-soft text-sm font-semibold text-fresh"
        >
          {t("cookedBy").charAt(0)}
        </span>
        <div className="max-w-[21rem]">
          <div className="overflow-hidden rounded-[1.125rem] rounded-es-md bg-surface">
            <div className="relative h-48">
              <Image
                src="/landing/challah2.webp"
                alt={t("cookedPhotoAlt")}
                fill
                sizes="21rem"
                className="object-cover"
              />
            </div>
            <div className="px-3.5 py-3">
              <p className="text-[0.8125rem] text-ink-muted">
                <b className="font-semibold text-ink">{t("cookedBy")}</b> {t("cookedWhat")} ·{" "}
                {t("cookedAgo")}
              </p>
              <p className="mt-1 text-[0.9375rem]">{t("cookedNote")}</p>
            </div>
          </div>
          <ul aria-label={t("reactionsLabel")} className="mt-1.5 flex gap-1.5">
            {reactions.map(([emoji, count], i) => (
              <li
                key={emoji}
                className={cn(
                  "rounded-full px-2.5 py-1 text-[0.8125rem] tabular-nums",
                  i === 0 ? "bg-accent-soft text-accent" : "bg-surface",
                )}
              >
                {t("reaction", { emoji, count })}
              </li>
            ))}
          </ul>
        </div>
      </div>

      <div className="flex flex-row-reverse items-end gap-2.5">
        <span
          aria-hidden
          className="grid size-8.5 shrink-0 place-items-center rounded-full bg-accent-soft text-sm font-semibold text-accent"
        >
          {t("postedBy").charAt(0)}
        </span>
        <div className="flex max-w-[21rem] items-center gap-3 rounded-[1.125rem] rounded-ee-md bg-surface p-2.5">
          <div className="relative size-16 shrink-0 overflow-hidden rounded-[0.625rem]">
            <Image
              src="/landing/hummus.webp"
              alt={t("postedPhotoAlt")}
              fill
              sizes="4rem"
              className="object-cover"
            />
          </div>
          <p className="text-sm">
            <span className="block text-[0.8125rem] text-ink-muted">{t("postedBy")}</span>
            <b className="font-semibold">{t("postedTitle")}</b>
          </p>
        </div>
      </div>

      <div className="flex items-center gap-3 rounded-[1.125rem] border border-dashed border-line-strong/50 bg-surface p-3.5">
        <span className="grid size-10.5 shrink-0 place-items-center rounded-full bg-accent-soft text-accent">
          <ForkIcon size={21} />
        </span>
        <p>
          <b className="font-semibold">{t("forkTitle")}</b>
          <span className="block text-[0.8125rem] text-ink-muted">{t("forkOf")}</span>
        </p>
      </div>
    </figure>
  );
}

const EXTRAS: { key: string; icon: ComponentType<{ size?: number }> }[] = [
  { key: "pantry", icon: PantryIcon },
  { key: "shopping", icon: CartIcon },
  { key: "print", icon: PrinterIcon },
  { key: "language", icon: LanguageIcon },
  { key: "offline", icon: WifiOffIcon },
  { key: "units", icon: RulerIcon },
];

function More() {
  const t = useTranslations("about.more");
  return (
    <section aria-labelledby="more" className="border-t border-line py-18 sm:py-22">
      <h2 id="more" className={cn(display, "text-2xl sm:text-[1.875rem]")}>
        {t("title")}
      </h2>
      <ul className="mt-8 grid gap-4 sm:grid-cols-2 lg:grid-cols-3 lg:gap-5">
        {EXTRAS.map(({ key, icon: Icon }) => (
          <li
            key={key}
            className="flex gap-4 rounded-[1.25rem] border border-line bg-surface p-5 sm:p-5.5"
          >
            <span className="grid size-11.5 shrink-0 place-items-center rounded-[0.875rem] bg-fresh-soft text-fresh">
              <Icon size={22} />
            </span>
            <div className="flex flex-col gap-1">
              <h3 className="text-[1.0625rem] font-semibold">{t(`items.${key}.title`)}</h3>
              <p className="text-pretty text-[0.9375rem] text-ink-muted">
                {t(`items.${key}.body`)}
              </p>
            </div>
          </li>
        ))}
      </ul>
    </section>
  );
}

function AndroidBand() {
  const t = useTranslations("about.android");
  return (
    <section
      id="android"
      aria-labelledby="android-title"
      className="flex scroll-mt-4 flex-col items-start gap-7 rounded-[1.75rem] bg-fresh-soft p-7 sm:p-11 md:flex-row md:items-center md:gap-8"
    >
      <span className="grid size-20 shrink-0 place-items-center rounded-[1.5rem] bg-fresh text-bg sm:size-22">
        <AndroidIcon size={46} />
      </span>
      <div className="flex flex-col items-start gap-2">
        <span className="rounded-full bg-bg px-2.5 py-0.5 text-[0.8125rem] font-medium text-fresh">
          {t("badge")}
        </span>
        <h2 id="android-title" className={cn(display, "text-2xl sm:text-[1.875rem]")}>
          {t("title")}
        </h2>
        <p className="max-w-xl text-pretty text-[1.0625rem] text-ink-soft">{t("body")}</p>
      </div>
      <Link
        href={appHref("/beta")}
        className="inline-flex min-h-12 shrink-0 items-center rounded-xl bg-fresh px-6 font-medium text-bg transition-opacity hover:opacity-90 md:ms-auto"
      >
        {t("cta")}
      </Link>
    </section>
  );
}

const COLLAGE = [
  { src: "/landing/hummus.webp", tilt: "-rotate-3 translate-y-2.5" },
  { src: "/landing/berry-toast.webp", tilt: "" },
  { src: "/landing/challah.webp", tilt: "rotate-3 translate-y-2.5" },
];

function Closing({ signedIn }: { signedIn: boolean }) {
  const t = useTranslations("about.closing");
  return (
    <section
      aria-labelledby="closing"
      className={cn(container, "pt-24 pb-22 text-center sm:pt-28")}
    >
      <div aria-hidden className="mx-auto mb-11 grid max-w-3xl grid-cols-3 gap-2.5 sm:gap-3.5">
        {COLLAGE.map(({ src, tilt }) => (
          <div
            key={src}
            className={cn("relative aspect-[4/5] overflow-hidden rounded-[1.375rem]", tilt)}
          >
            <Image
              src={src}
              alt=""
              fill
              sizes="(min-width: 768px) 15rem, 33vw"
              className="object-cover"
            />
          </div>
        ))}
      </div>
      <h2 id="closing" className={h2}>
        {t("title")}
      </h2>
      <p className="mx-auto mt-3.5 max-w-lg text-pretty text-lg text-ink-soft">{t("body")}</p>
      <div className="mt-8 flex flex-wrap justify-center gap-3">
        <Button asChild size="lg">
          <Link href={appHref("/")}>{t("ctaRecipes")}</Link>
        </Button>
        {!signedIn && (
          <Button asChild size="lg" variant="outline">
            <Link href={appHref("/register")}>{t("ctaSignUp")}</Link>
          </Button>
        )}
      </div>
    </section>
  );
}

function Footer() {
  const tn = useTranslations("nav");
  return (
    <footer className="border-t border-line text-sm text-ink-muted">
      <div className={cn(container, "flex flex-col items-center gap-2 py-5 sm:flex-row sm:gap-4")}>
        <Wordmark className="w-16 text-ink" />
        <nav aria-label={tn("footer")} className="sm:me-auto">
          <ul className="flex flex-wrap justify-center">
            {(
              [
                ["/recipes", "recipes"],
                ["/beta", "beta"],
                ["/privacy", "privacy"],
                ["/terms", "terms"],
              ] as const
            ).map(([href, key]) => (
              <li key={href}>
                <Link
                  href={appHref(href)}
                  className="inline-flex min-h-11 items-center rounded-md px-2 hover:text-ink"
                >
                  {tn(key)}
                </Link>
              </li>
            ))}
          </ul>
        </nav>
        <p>{tn("copyright", { year: new Date().getFullYear() })}</p>
      </div>
    </footer>
  );
}
