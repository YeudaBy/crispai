import Link from "next/link";
import { getTranslations } from "next-intl/server";
import { cookies } from "next/headers";
import type { ReactNode } from "react";

import { FloatingNav } from "@/components/floating-nav";
import { SiteHeader } from "@/components/site-header";
import { ThemePicker } from "@/components/theme-picker";
import { VerifyBanner } from "@/features/auth/verify-banner";
import { FoodPrefsProvider } from "@/features/food-prefs/food-prefs-context";
import { OfflineSync } from "@/features/offline/offline-sync";
import { getViewer } from "@/lib/session/server";
import { parseTheme, THEME_COOKIE } from "@/lib/theme";
import { aboutHref } from "@/lib/hosts";

/** Regular pages: header + content. Cooking mode lives outside this group (full screen). */
export default async function SiteLayout({ children }: { children: ReactNode }) {
  const [viewer, t, jar] = await Promise.all([getViewer(), getTranslations("nav"), cookies()]);
  return (
    <div className="flex min-h-dvh flex-col">
      <SiteHeader />
      {viewer && !viewer.email_verified ? <VerifyBanner /> : null}
      <main
        id="content"
        className="mx-auto w-full max-w-6xl flex-1 px-3 pt-4 pb-8 sm:px-4 sm:pt-8 lg:pb-10"
      >
        <FoodPrefsProvider signedIn={!!viewer}>{children}</FoodPrefsProvider>
      </main>
      <footer className="border-t border-line text-xs text-muted-foreground print:hidden">
        {/* Phones and tablets leave just enough room for the floating nav and the safe area. */}
        <div className="mx-auto flex max-w-6xl flex-col items-center px-3 pb-[calc(5.5rem+env(safe-area-inset-bottom))] sm:flex-row sm:gap-4 lg:pb-0">
          <nav aria-label={t("footer")} className="sm:me-auto">
            <ul className="flex flex-wrap justify-center">
              {(
                [
                  [aboutHref(), "about"],
                  ["/recipes", "recipes"],
                  ["/beta", "beta"],
                  ["/privacy", "privacy"],
                  ["/terms", "terms"],
                ] as const
              ).map(([href, key]) => (
                <li key={href}>
                  <Link
                    href={href}
                    className="inline-flex min-h-11 items-center rounded-md px-2 transition-colors outline-none hover:text-foreground focus-visible:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
                  >
                    {t(key)}
                  </Link>
                </li>
              ))}
            </ul>
          </nav>
          {/* Phones and tablets pick the theme in the header menu. */}
          <ThemePicker
            initial={parseTheme(jar.get(THEME_COOKIE)?.value)}
            className="hidden lg:flex"
          />
          <p className="-mt-2 sm:mt-0">{t("copyright", { year: new Date().getFullYear() })}</p>
        </div>
      </footer>
      <FloatingNav signedIn={viewer !== null} />
      <OfflineSync viewerId={viewer?.id ?? null} />
    </div>
  );
}
