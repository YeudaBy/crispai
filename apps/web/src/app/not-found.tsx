import Link from "next/link";
import { useTranslations } from "next-intl";

import { EmptyArt } from "@/components/empty-state";

export default function NotFound() {
  const t = useTranslations("emptyStates.notFound");
  return (
    <main
      id="content"
      className="mx-auto flex max-w-xl flex-col items-center gap-3 px-4 py-20 text-center"
    >
      <EmptyArt art="not_found" className="w-48" />
      <h1 className="text-3xl font-medium">{t("title")}</h1>
      <p className="text-ink-muted">{t("body")}</p>
      <Link
        href="/"
        className="mt-2 inline-flex min-h-11 items-center rounded-card border border-line px-4 font-medium"
      >
        {t("home")}
      </Link>
    </main>
  );
}
