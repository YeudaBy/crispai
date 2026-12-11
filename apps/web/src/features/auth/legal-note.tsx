import Link from "next/link";
import { useTranslations } from "next-intl";

const linkClass = "font-semibold underline underline-offset-2";

/**
 * The terms and privacy notice shown under every way to create an account. Google sign-in on
 * the login page can create an account too, so both pages show it.
 */
export function LegalNote() {
  const t = useTranslations("auth");
  return (
    <p className="mt-5 text-center text-sm text-ink-muted">
      {t.rich("legalNote", {
        terms: (chunks) => (
          <Link href="/terms" className={linkClass}>
            {chunks}
          </Link>
        ),
        privacy: (chunks) => (
          <Link href="/privacy" className={linkClass}>
            {chunks}
          </Link>
        ),
      })}
    </p>
  );
}
