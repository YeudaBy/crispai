import Link from "next/link";
import { useTranslations } from "next-intl";
import type { ComponentType, ReactNode } from "react";

import { BrandMark } from "@/components/brand-mark";
import {
  AndroidIcon,
  CartIcon,
  CheckIcon,
  ClockIcon,
  ForkIcon,
  LanguageIcon,
  PantryIcon,
  PlusIcon,
  PrinterIcon,
  RulerIcon,
  TextLargerIcon,
  TextSmallerIcon,
  WifiOffIcon,
} from "@/components/icons";
import { hasTaxonomyIcon, TaxonomyIcon } from "@/components/taxonomy-icon";
import { Button } from "@/components/ui/button";
import { landingPath } from "@/features/landing/landing";
import { appHref } from "@/lib/hosts";
import { cn } from "@/lib/utils";

import { CookDemo } from "./cook-demo";
import { ServingsDemo } from "./servings-demo";

export type AboutCategory = { id: string; slug: string; name: string };

const container = "mx-auto w-full max-w-6xl px-4 sm:px-6";
const display = "text-balance font-medium tracking-tight";

/**
 * The project's front door (the landing host's root, or /about when there is none): what CrispAI is, with small working pieces of the real
 * app instead of screenshots, and the ways in (the site and the Android beta). It has its own
 * slim header and footer, so it reads as a page about the product rather than a page in it.
 */
export function AboutPage({
  categories,
  signedIn,
}: {
  categories: readonly AboutCategory[];
  signedIn: boolean;
}) {
  const t = useTranslations("about");
  const tn = useTranslations("nav");

  return (
    <div className="flex min-h-dvh flex-col">
      <header className="sticky top-0 z-30 border-b border-line bg-bg/85 backdrop-blur-md">
        <div className={cn(container, "flex h-16 items-center gap-2")}>
          <Link
            href={appHref("/")}
            aria-label={t("nav.home")}
            className="-ms-1 flex min-h-11 items-center gap-2 rounded-card px-1"
          >
            <BrandMark className="size-8" />
            <span className="text-lg font-semibold tracking-tight">CrispAI</span>
          </Link>
          <nav aria-label={t("nav.label")} className="ms-auto flex items-center gap-1">
            <Link
              href={appHref("/recipes")}
              className="hidden min-h-11 items-center rounded-card px-3 text-ink-soft hover:text-ink sm:inline-flex"
            >
              {t("nav.recipes")}
            </Link>
            <Link
              href={appHref("/beta")}
              className="hidden min-h-11 items-center rounded-card px-3 text-ink-soft hover:text-ink sm:inline-flex"
            >
              {t("nav.android")}
            </Link>
            <Button asChild size="sm" className="ms-1 px-4 text-base">
              <Link href={appHref("/")}>{t("nav.openSite")}</Link>
            </Button>
          </nav>
        </div>
      </header>

      <main id="content" className="flex-1">
        <Hero />
        <Browse categories={categories} />

        <div className={container}>
          <Feature id="write" flip={false} visual={<EditorSketch />} />
          <Feature
            id="scale"
            flip
            visual={
              <Panel>
                <ServingsDemo />
              </Panel>
            }
          />
        </div>

        <CookBand />

        <div className={container}>
          <Feature id="share" flip={false} visual={<ShareSketch />} />
          <More />
          <AndroidBand />
        </div>

        <section aria-labelledby="closing" className={cn(container, "py-20 text-center sm:py-28")}>
          <h2 id="closing" className={cn(display, "text-[clamp(2rem,5vw,3.5rem)] leading-[1.05]")}>
            {t("closing.title")}
          </h2>
          <p className="mx-auto mt-4 max-w-xl text-pretty text-lg text-ink-soft">
            {t("closing.body")}
          </p>
          <div className="mt-8 flex flex-wrap justify-center gap-3">
            <Button asChild size="lg">
              <Link href={appHref("/")}>{t("closing.ctaRecipes")}</Link>
            </Button>
            {!signedIn && (
              <Button asChild size="lg" variant="outline">
                <Link href={appHref("/register")}>{t("closing.ctaSignUp")}</Link>
              </Button>
            )}
          </div>
        </section>
      </main>

      <footer className="border-t border-line text-sm text-ink-muted">
        <div className={cn(container, "flex flex-col items-center gap-2 py-6 sm:flex-row")}>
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
    </div>
  );
}

/** Fine-line drawings scattered around the phone, like the endpaper of a cookbook. */
const ENDPAPER = [
  { icon: "baking", at: "top-[8%] start-[7%] -rotate-12" },
  { icon: "salad", at: "top-[12%] end-[8%] rotate-6" },
  { icon: "soup", at: "bottom-[14%] start-[5%] rotate-3" },
  { icon: "dessert", at: "bottom-[8%] end-[10%] -rotate-6" },
  { icon: "drink", at: "top-[46%] end-[3%] rotate-12" },
  { icon: "breakfast", at: "top-[44%] start-[2%] -rotate-3" },
] as const;

function Hero() {
  const t = useTranslations("about.hero");
  return (
    <section
      aria-labelledby="hero"
      className={cn(
        container,
        "grid items-center gap-12 pt-12 pb-16 lg:grid-cols-[1.05fr_1fr] lg:gap-16 lg:pt-20 lg:pb-24",
      )}
    >
      <div className="flex animate-rise-in flex-col items-start gap-6">
        <p className="inline-flex items-center gap-2 text-sm text-ink-muted">
          <span aria-hidden className="size-2 rounded-full bg-leaf" />
          {t("eyebrow")}
        </p>
        <h1 id="hero" className={cn(display, "text-[clamp(2.5rem,6.2vw,4.75rem)] leading-[1.02]")}>
          {t("title")}
        </h1>
        <p className="max-w-xl text-pretty text-lg leading-relaxed text-ink-soft sm:text-xl">
          {t("lede")}
        </p>
        <div className="flex flex-wrap gap-3">
          <Button asChild size="lg">
            <Link href={appHref("/")}>{t("ctaSite")}</Link>
          </Button>
          <Button asChild size="lg" variant="outline">
            <Link href={appHref("/beta")}>
              <AndroidIcon size={20} className="text-leaf" />
              {t("ctaAndroid")}
            </Link>
          </Button>
        </div>
        <p className="text-sm text-ink-muted">{t("androidNote")}</p>
      </div>

      <div className="relative isolate flex justify-center overflow-hidden rounded-[2rem] bg-surface-2 px-6 py-10 sm:py-14">
        {ENDPAPER.map(({ icon, at }) => (
          <TaxonomyIcon
            key={icon}
            name={icon}
            className={cn(
              "absolute -z-10 hidden size-16 text-ink-muted/70 sm:block lg:size-20",
              at,
            )}
          />
        ))}
        <div className="w-full max-w-[19.75rem] rounded-[2.25rem] border border-line-strong bg-surface p-1.5">
          <CookDemo />
        </div>
      </div>
    </section>
  );
}

function Browse({ categories }: { categories: readonly AboutCategory[] }) {
  const t = useTranslations("about.browse");
  if (!categories.length) return null;
  return (
    <section aria-labelledby="browse" className="border-y border-line bg-surface">
      <div className={cn(container, "flex flex-col gap-6 py-10 sm:py-12")}>
        <div className="flex items-baseline gap-4">
          <h2 id="browse" className={cn(display, "text-2xl sm:text-3xl")}>
            {t("title")}
          </h2>
          <Link href={appHref("/recipes")} className="ms-auto text-accent hover:text-ink">
            {t("all")}
          </Link>
        </div>
        <ul
          aria-label={t("label")}
          className="grid grid-cols-2 gap-px overflow-hidden rounded-card border border-line bg-line sm:grid-cols-5"
        >
          {categories.map((c) => (
            <li key={c.id} className="bg-surface">
              <Link
                href={appHref(landingPath("category", c.slug))}
                className="group flex min-h-24 flex-col items-start justify-between gap-3 p-4 outline-none transition-colors hover:bg-surface-2 focus-visible:ring-2 focus-visible:ring-focus focus-visible:ring-inset"
              >
                {hasTaxonomyIcon(c.slug) ? (
                  <TaxonomyIcon
                    name={c.slug}
                    className="size-9 text-ink-soft transition-transform duration-300 ease-out group-hover:-rotate-6"
                  />
                ) : (
                  <span aria-hidden className="size-9" />
                )}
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
  id,
  flip,
  visual,
}: {
  id: "write" | "scale" | "share";
  flip: boolean;
  visual: ReactNode;
}) {
  const t = useTranslations(`about.${id}`);
  return (
    <section
      aria-labelledby={id}
      className="grid items-center gap-10 border-b border-line py-16 sm:py-24 lg:grid-cols-2 lg:gap-20"
    >
      <div className={cn("flex flex-col gap-4", flip && "lg:order-2")}>
        <Kicker>{t("kicker")}</Kicker>
        <h2 id={id} className={cn(display, "text-[clamp(1.875rem,3.6vw,2.875rem)] leading-[1.08]")}>
          {t("title")}
        </h2>
        <p className="max-w-lg text-pretty text-lg leading-relaxed text-ink-soft">{t("body")}</p>
      </div>
      <div className={cn(flip && "lg:order-1")}>{visual}</div>
    </section>
  );
}

function Kicker({ children }: { children: ReactNode }) {
  return (
    <p className="flex items-center gap-3 text-sm text-ink-muted">
      <span aria-hidden className="h-px w-8 bg-accent" />
      {children}
    </p>
  );
}

function Panel({ children, className }: { children: ReactNode; className?: string }) {
  return (
    <div className={cn("rounded-[1.25rem] border border-line bg-surface p-5 sm:p-7", className)}>
      {children}
    </div>
  );
}

/** A still of the editor: a typed ingredient line split into its parts, and a suggested timer. */
function EditorSketch() {
  const t = useTranslations("about.write");
  const parts = ["quantity", "unit", "name", "note"] as const;
  return (
    <Panel>
      <figure aria-label={t("demoLabel")} className="flex flex-col gap-5">
        <div className="flex items-center justify-between text-sm">
          <span className="text-ink-muted">{t("ingredients")}</span>
          <span className="inline-flex items-center gap-1 text-fresh">
            <CheckIcon size={16} />
            {t("saved")}
          </span>
        </div>
        <div className="flex min-h-11 items-center rounded-card border border-line-strong bg-bg px-3">
          {t("typed")}
          <span aria-hidden className="ms-0.5 h-5 w-0.5 animate-pulse bg-accent" />
        </div>
        <dl className="grid grid-cols-4 gap-2">
          {parts.map((part) => (
            <div key={part} className="flex flex-col gap-1">
              <dt className="text-xs text-ink-muted">{t(`parts.${part}`)}</dt>
              <dd className="rounded-full bg-surface-2 px-3 py-1.5 text-center text-sm font-medium">
                {t(`values.${part}`)}
              </dd>
            </div>
          ))}
        </dl>
        <div className="flex flex-col gap-3 border-t border-line pt-5">
          <p className="leading-relaxed text-ink-soft">
            {t("stepBefore")}
            <mark className="rounded bg-accent-soft px-1 text-accent">{t("stepTime")}</mark>
            {t("stepAfter")}
          </p>
          <span className="inline-flex min-h-9 items-center gap-1.5 self-start rounded-full border border-dashed border-accent px-3 text-sm text-accent">
            <PlusIcon size={16} />
            {t("suggestion")}
          </span>
        </div>
      </figure>
    </Panel>
  );
}

/** Cooking mode's dark theme as a full-width band, so the page changes pace here. */
function CookBand() {
  const t = useTranslations("about.cook");
  const points = ["timers", "hands", "text", "themes"] as const;
  const timers = t.raw("trayTimers") as { label: string; time: string }[];
  return (
    <section aria-labelledby="cook" data-cook-theme="dark" className="bg-bg text-ink">
      <div className={cn(container, "grid gap-12 py-20 sm:py-28 lg:grid-cols-2 lg:gap-20")}>
        <div className="flex flex-col gap-4">
          <Kicker>{t("kicker")}</Kicker>
          <h2
            id="cook"
            className={cn(display, "text-[clamp(1.875rem,3.6vw,2.875rem)] leading-[1.08]")}
          >
            {t("title")}
          </h2>
          <p className="max-w-lg text-pretty text-lg leading-relaxed text-ink-soft">{t("body")}</p>
          <dl className="mt-6 grid gap-x-8 gap-y-6 sm:grid-cols-2">
            {points.map((p) => (
              <div key={p} className="flex flex-col gap-1 border-t border-line pt-4">
                <dt className="font-medium">{t(`points.${p}.title`)}</dt>
                <dd className="text-pretty text-ink-muted">{t(`points.${p}.body`)}</dd>
              </div>
            ))}
          </dl>
        </div>

        <figure
          aria-label={t("trayLabel")}
          className="flex flex-col justify-center gap-3 self-center"
        >
          {timers.map((timer, i) => (
            <div
              key={timer.label}
              className="flex items-center gap-4 rounded-[1.25rem] border border-line bg-surface px-5 py-4"
            >
              <ClockIcon size={22} className={i === 0 ? "text-accent" : "text-ink-muted"} />
              <span className="text-ink-soft">{timer.label}</span>
              <span className="ms-auto text-4xl font-medium tabular-nums tracking-tight sm:text-5xl">
                {timer.time}
              </span>
            </div>
          ))}
          <div className="flex items-center gap-3 self-end rounded-full border border-line bg-surface p-1.5 text-ink-soft">
            <span className="grid size-10 place-items-center rounded-full bg-surface-2">
              <TextSmallerIcon />
            </span>
            <span className="text-sm tabular-nums">32</span>
            <span className="grid size-10 place-items-center rounded-full bg-surface-2">
              <TextLargerIcon />
            </span>
          </div>
        </figure>
      </div>
    </section>
  );
}

/** A remix that credits its source, and an "I cooked this" post under it. */
function ShareSketch() {
  const t = useTranslations("about.share");
  return (
    <figure aria-label={t("demoLabel")} className="flex flex-col gap-3">
      <Panel className="flex items-start gap-4">
        <span className="grid size-11 shrink-0 place-items-center rounded-full bg-accent-soft text-accent">
          <ForkIcon size={22} />
        </span>
        <div className="flex flex-col gap-1">
          <p className="text-lg font-medium">{t("forkTitle")}</p>
          <p className="text-sm text-ink-muted">{t("forkOf")}</p>
        </div>
      </Panel>
      <Panel className="flex gap-4 sm:ms-10">
        <div className="grid aspect-square w-24 shrink-0 place-items-center rounded-tile bg-surface-2 sm:w-32">
          <TaxonomyIcon name="baking" className="size-12 text-ink-soft sm:size-16" />
        </div>
        <div className="flex min-w-0 flex-col gap-2">
          <div className="flex items-center gap-2">
            <span
              aria-hidden
              className="grid size-8 place-items-center rounded-full bg-fresh-soft text-sm font-medium text-fresh"
            >
              ד
            </span>
            <p className="text-sm">
              <span className="font-medium">{t("cookedBy")}</span>
              <span className="text-ink-muted"> · {t("cookedAgo")}</span>
            </p>
          </div>
          <p className="text-pretty text-ink-soft">{t("cookedNote")}</p>
        </div>
      </Panel>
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
    <section aria-labelledby="more" className="py-16 sm:py-24">
      <h2 id="more" className={cn(display, "text-2xl sm:text-3xl")}>
        {t("title")}
      </h2>
      <ul className="mt-8 grid gap-x-10 gap-y-8 sm:grid-cols-2 lg:grid-cols-3">
        {EXTRAS.map(({ key, icon: Icon }) => (
          <li key={key} className="flex gap-4 border-t border-line pt-5">
            <span className="grid size-10 shrink-0 place-items-center rounded-full bg-fresh-soft text-fresh">
              <Icon size={20} />
            </span>
            <div className="flex flex-col gap-1">
              <h3 className="font-medium">{t(`items.${key}.title`)}</h3>
              <p className="text-pretty text-ink-muted">{t(`items.${key}.body`)}</p>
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
      aria-labelledby="android"
      className="flex flex-col gap-8 rounded-[2rem] bg-fresh-soft p-8 sm:p-12 md:flex-row md:items-center"
    >
      <AndroidIcon size={64} className="shrink-0 text-fresh" />
      <div className="flex flex-col gap-3">
        <h2 id="android" className={cn(display, "text-2xl sm:text-4xl")}>
          {t("title")}
        </h2>
        <p className="max-w-xl text-pretty text-lg text-ink-soft">{t("body")}</p>
      </div>
      <Button asChild size="lg" className="md:ms-auto">
        <Link href={appHref("/beta")}>{t("cta")}</Link>
      </Button>
    </section>
  );
}
