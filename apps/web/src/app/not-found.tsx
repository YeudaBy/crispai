import { useTranslations } from "next-intl";

export default function NotFound() {
  const t = useTranslations("recipe");
  return (
    <main id="content" className="mx-auto max-w-xl px-4 py-20 text-center">
      <h1 className="text-3xl font-medium">{t("notFoundTitle")}</h1>
      <p className="mt-3 text-ink-muted">{t("notFoundBody")}</p>
    </main>
  );
}
