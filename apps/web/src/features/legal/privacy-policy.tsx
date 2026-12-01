import { useTranslations } from "next-intl";

type Section = { heading: string; body: string[]; items: string[] };

/** The privacy policy (linked from Google Play and the site footer). Text lives in `privacy.*`. */
export function PrivacyPolicy() {
  const t = useTranslations("privacy");
  const sections = t.raw("sections") as Section[];
  const email = t("contactEmail");
  return (
    <article className="mx-auto flex max-w-3xl flex-col gap-8 leading-relaxed">
      <header className="flex flex-col gap-2">
        <h1 className="text-3xl font-bold">{t("title")}</h1>
        <p className="text-ink-muted">{t("updated")}</p>
        <p>{t("intro")}</p>
      </header>
      {sections.map((section) => (
        <section key={section.heading} className="flex flex-col gap-3">
          <h2 className="text-xl font-bold">{section.heading}</h2>
          {section.body.map((paragraph) => (
            <p key={paragraph}>{paragraph}</p>
          ))}
          {section.items.length > 0 ? (
            <ul className="flex list-disc flex-col gap-2 ps-6">
              {section.items.map((item) => (
                <li key={item}>{item}</li>
              ))}
            </ul>
          ) : null}
        </section>
      ))}
      <section className="flex flex-col gap-3">
        <h2 className="text-xl font-bold">{t("contactHeading")}</h2>
        <p>
          {t("contactBody")}{" "}
          <a
            href={`mailto:${email}`}
            dir="ltr"
            className="inline-flex min-h-11 items-center font-semibold underline"
          >
            {email}
          </a>
        </p>
      </section>
    </article>
  );
}
