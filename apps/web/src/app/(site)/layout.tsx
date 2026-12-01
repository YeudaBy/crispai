import Link from "next/link";
import { getTranslations } from "next-intl/server";
import type { ReactNode } from "react";

import { SiteHeader } from "@/components/site-header";
import { VerifyBanner } from "@/features/auth/verify-banner";
import { getViewer } from "@/lib/session/server";

/** Regular pages: header + content. Cooking mode lives outside this group (full screen). */
export default async function SiteLayout({ children }: { children: ReactNode }) {
  const [viewer, t] = await Promise.all([getViewer(), getTranslations("nav")]);
  return (
    <>
      <SiteHeader />
      {viewer && !viewer.email_verified ? <VerifyBanner /> : null}
      <main id="content" className="mx-auto max-w-5xl px-4 py-6 sm:py-10">
        {children}
      </main>
      <footer className="border-t border-line print:hidden">
        <nav aria-label={t("footer")} className="mx-auto max-w-5xl px-4 py-2 text-sm">
          <Link
            href="/privacy"
            className="inline-flex min-h-11 items-center text-ink-muted underline hover:text-ink"
          >
            {t("privacy")}
          </Link>
        </nav>
      </footer>
    </>
  );
}
