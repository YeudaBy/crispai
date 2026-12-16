import Link from "next/link";
import { useTranslations } from "next-intl";

import { ArrowNarrowIcon, SwipeIcon } from "@/components/icons";

/** The home page's way into "מה בא לי?": the whole card is the link. Works on server and client. */
export function SwipeEntry() {
  const t = useTranslations("home.swipeCard");
  return (
    <Link
      href="/swipe"
      className="group flex items-center gap-4 rounded-card border border-line bg-surface p-4 outline-none transition-colors duration-(--duration-fast) hover:border-ink-muted focus-visible:ring-2 focus-visible:ring-focus sm:p-5"
    >
      <span
        aria-hidden
        className="flex size-14 shrink-0 items-center justify-center rounded-full bg-accent-soft text-accent"
      >
        <SwipeIcon size={28} />
      </span>
      <span className="flex flex-1 flex-col gap-0.5">
        <span className="font-semibold sm:text-lg">{t("title")}</span>
        <span className="text-sm text-ink-muted">{t("body")}</span>
      </span>
      <span className="hidden items-center gap-1 font-medium text-accent sm:inline-flex">
        {t("cta")}
        <ArrowNarrowIcon size={18} className="rtl:-scale-x-100" />
      </span>
    </Link>
  );
}
