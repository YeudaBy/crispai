import { useTranslations } from "next-intl";

type Section = { heading: string; body: string[]; items: string[]; ordered?: boolean };

export type LegalNamespace = "privacy" | "terms" | "accountDeletion";

/**
 * A legal page (privacy policy, terms of use, account deletion), linked from Google Play and the
 * site footer. Text lives in `<namespace>.*` in the message files.
 */
export function LegalDocument({ namespace }: { namespace: LegalNamespace }) {
  const t = useTranslations(namespace);
  const sections = t.raw("sections") as Section[];
  const email = t("contactEmail");
  return (
    <article className="mx-auto flex max-w-3xl flex-col gap-8 leading-relaxed">
      <header className="flex flex-col gap-2">
        <h1 className="text-3xl font-medium">{t("title")}</h1>
        <p className="text-ink-muted">{t("updated")}</p>
        <p>{t("intro")}</p>
      </header>
      {sections.map((section) => {
        const List = section.ordered ? "ol" : "ul";
        const marker = section.ordered ? "list-decimal" : "list-disc";
        return (
          <section key={section.heading} className="flex flex-col gap-3">
            <h2 className="text-xl font-medium">{section.heading}</h2>
            {section.body.map((paragraph) => (
              <p key={paragraph}>{paragraph}</p>
            ))}
            {section.items.length > 0 ? (
              <List className={`flex flex-col gap-2 ps-6 ${marker}`}>
                {section.items.map((item) => (
                  <li key={item}>{item}</li>
                ))}
              </List>
            ) : null}
          </section>
        );
      })}
      <section className="flex flex-col gap-3">
        <h2 className="text-xl font-medium">{t("contactHeading")}</h2>
        <p>
          {t("contactBody")}{" "}
          <a
            href={`mailto:${email}`}
            dir="ltr"
            className="inline-flex min-h-11 items-center font-medium text-accent hover:text-ink"
          >
            {email}
          </a>
        </p>
      </section>
    </article>
  );
}
