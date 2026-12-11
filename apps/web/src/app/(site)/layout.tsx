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
    <>
      <SiteHeader />
      {viewer && !viewer.email_verified ? <VerifyBanner /> : null}
      <main id="content" className="mx-auto max-w-6xl px-3 pt-4 pb-8 sm:px-4 sm:pt-8 lg:pb-10">
        {children}
      </main>
      <footer className="border-t border-line print:hidden">
        <nav aria-label={t("footer")} className="mx-auto max-w-6xl px-4 pt-2 pb-28 text-sm lg:pb-2">
          <ul className="flex flex-wrap gap-x-6">
            {(
              [
                ["/beta", "beta"],
                ["/privacy", "privacy"],
                ["/terms", "terms"],
                ["/delete-account", "deleteAccount"],
              ] as const
            ).map(([href, key]) => (
              <li key={href}>
                <Link
                  href={href}
                  className="inline-flex min-h-11 items-center text-ink-muted underline hover:text-ink"
                >
                  {t(key)}
                </Link>
              </li>
            ))}
          </ul>
        </nav>
      </footer>
      <FloatingNav signedIn={viewer !== null} />
      <OfflineSync viewerId={viewer?.id ?? null} />
    </>
  );
}
