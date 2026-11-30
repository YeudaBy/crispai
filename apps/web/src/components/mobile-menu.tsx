"use client";

import { usePathname } from "next/navigation";
import type { ReactNode } from "react";

/**
 * Phone and tablet menu. A native <details> works without JavaScript; it is re-mounted on every
 * navigation so it closes once a link is followed.
 */
export function MobileMenu({ label, children }: { label: string; children: ReactNode }) {
  const pathname = usePathname();
  return (
    <details key={pathname} className="group relative lg:hidden">
      <summary
        aria-label={label}
        className="flex size-11 cursor-pointer list-none items-center justify-center rounded-full text-2xl hover:bg-surface-2 [&::-webkit-details-marker]:hidden"
      >
        <span aria-hidden className="group-open:hidden">
          ☰
        </span>
        <span aria-hidden className="hidden group-open:inline">
          ✕
        </span>
      </summary>
      <div className="absolute end-0 top-12 z-30 w-60 rounded-card border border-line bg-surface p-2 shadow-lg">
        {children}
      </div>
    </details>
  );
}
