"use client";

import { useTranslations } from "next-intl";

import { EmptyArt } from "@/components/empty-state";

/** Shown inside the site's frame when a page fails to render. */
export default function SiteError({
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  const t = useTranslations("emptyStates.error");
  return (
    <div
      role="alert"
      className="mx-auto flex max-w-xl flex-col items-center gap-3 py-16 text-center"
    >
      <EmptyArt art="not_found" className="w-48" />
      <h1 className="text-3xl font-medium">{t("title")}</h1>
      <p className="text-ink-muted">{t("body")}</p>
      <button
        type="button"
        onClick={reset}
        className="mt-2 inline-flex min-h-11 items-center rounded-card border border-line px-4 font-medium"
      >
        {t("retry")}
      </button>
    </div>
  );
}
