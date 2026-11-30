import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { signOut } from "@/features/auth/actions";
import { getViewer } from "@/lib/session/server";

const navLink =
  "inline-flex min-h-11 items-center rounded-full px-3 font-semibold hover:bg-surface-2";

export async function SiteHeader() {
  const [t, viewer] = await Promise.all([getTranslations(), getViewer()]);
  return (
    <header className="border-b border-line bg-surface print:hidden">
      <div className="mx-auto flex max-w-5xl items-center justify-between gap-4 px-4 py-2">
        <Link href="/" className="text-xl font-bold tracking-tight text-accent">
          {t("meta.siteName")}
        </Link>
        <nav aria-label={t("nav.account")}>
          {viewer ? (
            <ul className="flex items-center gap-1">
              <li>
                <Link
                  href={`/@${viewer.handle}`}
                  className={navLink}
                  aria-label={t("nav.myProfile")}
                >
                  {viewer.display_name}
                </Link>
              </li>
              <li>
                <Link href="/settings" className={navLink}>
                  {t("nav.settings")}
                </Link>
              </li>
              <li>
                <form action={signOut}>
                  <button type="submit" className={navLink}>
                    {t("nav.signOut")}
                  </button>
                </form>
              </li>
            </ul>
          ) : (
            <ul className="flex items-center gap-1">
              <li>
                <Link href="/login" className={navLink}>
                  {t("nav.signIn")}
                </Link>
              </li>
              <li>
                <Link
                  href="/register"
                  className="inline-flex min-h-11 items-center rounded-full bg-accent px-4 font-semibold text-accent-ink hover:opacity-90"
                >
                  {t("nav.signUp")}
                </Link>
              </li>
            </ul>
          )}
        </nav>
      </div>
    </header>
  );
}
