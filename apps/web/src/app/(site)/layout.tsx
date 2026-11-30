import type { ReactNode } from "react";

import { SiteHeader } from "@/components/site-header";
import { VerifyBanner } from "@/features/auth/verify-banner";
import { getViewer } from "@/lib/session/server";

/** Regular pages: header + content. Cooking mode lives outside this group (full screen). */
export default async function SiteLayout({ children }: { children: ReactNode }) {
  const viewer = await getViewer();
  return (
    <>
      <SiteHeader />
      {viewer && !viewer.email_verified ? <VerifyBanner /> : null}
      <main id="content" className="mx-auto max-w-6xl px-3 py-4 sm:px-4 sm:py-8">
        {children}
      </main>
    </>
  );
}
