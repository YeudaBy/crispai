"use client";

import { usePathname } from "next/navigation";
import type { ReactNode } from "react";

import { CloseIcon, MenuIcon } from "./icons";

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
        className="flex size-11 cursor-pointer list-none items-center justify-center rounded-full hover:bg-surface-2 [&::-webkit-details-marker]:hidden"
      >
        <MenuIcon size={24} className="group-open:hidden" />
        <CloseIcon size={24} className="hidden group-open:block" />
      </summary>
      <div className="absolute end-0 top-12 z-30 w-60 rounded-card border border-line bg-surface p-2 shadow-lg">
        {children}
      </div>
    </details>
  );
}
