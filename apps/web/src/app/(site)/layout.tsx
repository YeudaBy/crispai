import type { ReactNode } from "react";

import { SiteHeader } from "@/components/site-header";

/** Regular pages: header + content. Cooking mode lives outside this group (full screen). */
export default function SiteLayout({ children }: { children: ReactNode }) {
  return (
    <>
      <SiteHeader />
      <main id="content" className="mx-auto max-w-5xl px-4 py-6 sm:py-10">
        {children}
      </main>
    </>
  );
}
