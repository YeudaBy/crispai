import { useTranslations } from "next-intl";

/** The Google Group that Play's closed test is open to. Joining it is what lets someone install. */
export const TESTERS_GROUP_URL = "https://groups.google.com/g/crispai-testers";

/**
 * Play's opt-in page for the closed test. It only works once a build is in the closed track,
 * so until then step 2 says the link is on its way.
 */
export const PLAY_OPT_IN_URL: string | null = null;

const action =
  "inline-flex min-h-11 items-center justify-center rounded-card bg-accent px-5 font-medium text-accent-ink transition-colors hover:bg-accent/90";

/** The closed-beta guide: three steps to get the Android app from Google Play's closed test. */
export function BetaGuide({ playOptInUrl = PLAY_OPT_IN_URL }: { playOptInUrl?: string | null }) {
  const t = useTranslations("beta");
  const steps = [
    {
      key: "group",
      body: t("steps.group.body"),
      cta: (
        <a href={TESTERS_GROUP_URL} target="_blank" rel="noopener noreferrer" className={action}>
          {t("steps.group.cta")}
        </a>
      ),
    },
    {
      key: "play",
      body: t("steps.play.body"),
      cta: playOptInUrl ? (
        <a href={playOptInUrl} target="_blank" rel="noopener noreferrer" className={action}>
          {t("steps.play.cta")}
        </a>
      ) : (
        <p className="inline-flex min-h-11 items-center rounded-card border border-dashed border-line-strong px-4 text-ink-muted">
          {t("steps.play.soon")}
        </p>
      ),
    },
    { key: "stay", body: t("steps.stay.body"), cta: null },
  ] as const;

  return (
    <article className="mx-auto flex max-w-2xl flex-col gap-8 sm:pt-6">
      <header className="flex flex-col gap-3">
        <h1 className="text-balance text-4xl leading-[1.1] tracking-tight sm:text-5xl">
          {t("title")}
        </h1>
        <p className="text-pretty text-lg text-ink-soft">{t("intro")}</p>
      </header>

      <ol className="flex flex-col gap-4">
        {steps.map((step, i) => (
          <li
            key={step.key}
            className="flex gap-4 rounded-card border border-line bg-surface p-5 sm:p-6"
          >
            <span
              aria-hidden
              className="flex size-9 shrink-0 items-center justify-center rounded-full bg-accent-soft font-medium text-accent"
            >
              {i + 1}
            </span>
            <div className="flex min-w-0 flex-col items-start gap-3">
              <h2 className="text-xl font-medium">{t(`steps.${step.key}.title`)}</h2>
              <p className="text-pretty text-ink-soft">{step.body}</p>
              {step.cta}
            </div>
          </li>
        ))}
      </ol>

      <section className="flex flex-col gap-2 rounded-card bg-surface-2 p-5 sm:p-6">
        <h2 className="text-lg font-medium">{t("account.title")}</h2>
        <p className="text-pretty text-ink-soft">{t("account.body")}</p>
      </section>
    </article>
  );
}
