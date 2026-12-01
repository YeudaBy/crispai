import type { ReactNode } from "react";

import { FloatingNav } from "@/components/floating-nav";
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
      <main id="content" className="mx-auto max-w-6xl px-3 pt-4 pb-32 sm:px-4 sm:pt-8 lg:pb-10">
        {children}
      </main>
      <FloatingNav signedIn={viewer !== null} />
    </>
  );
}
