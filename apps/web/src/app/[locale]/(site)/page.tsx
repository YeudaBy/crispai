import { useTranslations } from "next-intl";
import { setRequestLocale } from "next-intl/server";
import { use } from "react";

export default function HomePage({ params }: { params: Promise<{ locale: string }> }) {
  const { locale } = use(params);
  setRequestLocale(locale);
  const t = useTranslations("home");
  return (
    <section className="py-10 text-center sm:py-20">
      <h1 className="text-balance text-4xl font-extrabold tracking-tight sm:text-5xl">
        {t("title")}
      </h1>
      <p className="mx-auto mt-4 max-w-xl text-pretty text-lg text-ink-muted">{t("subtitle")}</p>
    </section>
  );
}
