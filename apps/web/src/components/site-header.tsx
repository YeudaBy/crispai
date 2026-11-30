import { unwrap } from "@crispai/api-client";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { signOut } from "@/features/auth/actions";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";

const navLink =
  "inline-flex min-h-11 items-center gap-1 rounded-full px-3 font-semibold hover:bg-surface-2";

export async function SiteHeader() {
  const [t, viewer] = await Promise.all([getTranslations(), getViewer()]);
  const unread = viewer
    ? await serverApi()
        .then((api) => api.GET("/v1/notifications/unread-count"))
        .then(unwrap)
        .then((r) => r.unread)
        .catch(() => 0)
    : 0;
  return (
    <header className="border-b border-line bg-surface print:hidden">
      <div className="mx-auto flex max-w-5xl flex-wrap items-center justify-between gap-x-4 gap-y-1 px-4 py-2">
        <Link href="/" className="text-xl font-bold tracking-tight text-accent">
          {t("meta.siteName")}
        </Link>
        <nav aria-label={t("nav.main")} className="order-last w-full sm:order-none sm:w-auto">
          <ul className="flex flex-wrap items-center gap-1">
            <li>
              <Link href="/search" className={navLink}>
                <span aria-hidden>🔍</span> {t("nav.search")}
              </Link>
            </li>
            {viewer && (
              <>
                <li>
                  <Link href="/kitchen" className={navLink}>
                    {t("nav.kitchen")}
                  </Link>
                </li>
                <li>
                  <Link href="/saved" className={navLink}>
                    {t("nav.saved")}
                  </Link>
                </li>
              </>
            )}
          </ul>
        </nav>
        <nav aria-label={t("nav.account")}>
          {viewer ? (
            <ul className="flex items-center gap-1">
              <li>
                <Link
                  href="/new"
                  className="inline-flex min-h-11 items-center rounded-full bg-accent px-4 font-semibold text-accent-ink hover:opacity-90"
                >
                  + {t("nav.newRecipe")}
                </Link>
              </li>
              <li>
                <Link
                  href="/notifications"
                  className={`${navLink} relative`}
                  aria-label={
                    unread ? t("nav.notificationsCount", { count: unread }) : t("nav.notifications")
                  }
                >
                  <span aria-hidden>🔔</span>
                  {unread > 0 && (
                    <span
                      aria-hidden
                      className="min-w-5 rounded-full bg-accent px-1.5 text-center text-xs text-accent-ink"
                    >
                      {unread > 99 ? "99+" : unread}
                    </span>
                  )}
                </Link>
              </li>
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
