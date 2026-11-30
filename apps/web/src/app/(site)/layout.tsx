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
      <main id="content" className="mx-auto max-w-5xl px-4 py-6 sm:py-10">
        {children}
      </main>
    </>
  );
}
