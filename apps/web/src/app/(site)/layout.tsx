import Link from "next/link";
import { getTranslations } from "next-intl/server";
import type { ReactNode } from "react";

import { FloatingNav } from "@/components/floating-nav";
import { SiteHeader } from "@/components/site-header";
import { VerifyBanner } from "@/features/auth/verify-banner";
import { OfflineSync } from "@/features/offline/offline-sync";
import { getViewer } from "@/lib/session/server";

/** Regular pages: header + content. Cooking mode lives outside this group (full screen). */
export default async function SiteLayout({ children }: { children: ReactNode }) {
  const [viewer, t] = await Promise.all([getViewer(), getTranslations("nav")]);
  return (
    <div className="flex min-h-dvh flex-col">
      <SiteHeader />
      {viewer && !viewer.email_verified ? <VerifyBanner /> : null}
      <main
        id="content"
        className="mx-auto w-full max-w-6xl flex-1 px-3 pt-4 pb-8 sm:px-4 sm:pt-8 lg:pb-10"
      >
        {children}
      </main>
      <footer className="border-t border-line text-sm text-muted-foreground print:hidden">
        {/* Phones and tablets leave room for the bottom bar (FloatingNav) and the safe area. */}
        <div className="mx-auto flex max-w-6xl flex-col items-center gap-2 px-4 pt-3 pb-[calc(7rem+env(safe-area-inset-bottom))] sm:flex-row sm:justify-between lg:pb-3">
          <nav aria-label={t("footer")}>
            <ul className="grid grid-cols-2 gap-x-2 sm:flex sm:flex-wrap sm:gap-x-1">
              {(
                [
                  ["/beta", "beta"],
                  ["/privacy", "privacy"],
                  ["/terms", "terms"],
                  ["/delete-account", "deleteAccount"],
                ] as const
              ).map(([href, key]) => (
                <li key={href} className="flex justify-center">
                  <Link
                    href={href}
                    className="inline-flex min-h-11 items-center rounded-md px-3 underline-offset-4 transition-colors outline-none hover:text-foreground hover:underline focus-visible:text-foreground focus-visible:underline focus-visible:ring-2 focus-visible:ring-ring"
                  >
                    {t(key)}
                  </Link>
                </li>
              ))}
            </ul>
          </nav>
          <p className="text-xs">{t("copyright", { year: new Date().getFullYear() })}</p>
        </div>
      </footer>
      <FloatingNav signedIn={viewer !== null} />
      <OfflineSync viewerId={viewer?.id ?? null} />
    </div>
  );
}
