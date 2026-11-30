import { useLocale, useTranslations } from "next-intl";

import { Link } from "@/i18n/navigation";

import { LocaleSwitch } from "./locale-switch";

export function SiteHeader() {
  const t = useTranslations();
  const locale = useLocale();
  return (
    <header className="border-b border-line bg-surface print:hidden">
      <div className="mx-auto flex max-w-5xl items-center justify-between gap-4 px-4 py-3">
        <Link
          href="/"
          className="text-xl font-bold tracking-tight text-accent"
          aria-label={t("nav.home")}
        >
          {t("meta.siteName")}
        </Link>
        <LocaleSwitch current={locale} label={t("nav.switchTo")} />
      </div>
    </header>
  );
}
