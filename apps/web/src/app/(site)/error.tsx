"use client";

import { useTranslations } from "next-intl";

import { EmptyArt } from "@/components/empty-state";
import { Button } from "@/components/ui/button";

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
      <Button type="button" onClick={reset} variant="outline" className="mt-2">
        {t("retry")}
      </Button>
    </div>
  );
}
