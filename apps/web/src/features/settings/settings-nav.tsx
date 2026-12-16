"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";

import { cn } from "@/lib/utils";

const TABS = [
  { href: "/settings", key: "settings.accountTab" },
  { href: "/settings/profile", key: "settings.profileTab" },
  { href: "/settings/verification", key: "verification.tab" },
] as const;

/** Tabs between account settings, the public profile and the verified badge. */
export function SettingsNav() {
  const t = useTranslations();
  const path = usePathname();
  return (
    <nav aria-label={t("settings.title")}>
      <ul className="flex gap-1 rounded-card bg-surface-2 p-1">
        {TABS.map(({ href, key }) => {
          const current = path === href;
          return (
            <li key={href} className="flex-1">
              <Link
                href={href}
                aria-current={current ? "page" : undefined}
                className={cn(
                  "flex min-h-11 items-center justify-center rounded-tile px-3 font-medium text-ink-muted transition-colors duration-(--duration-fast) outline-none hover:text-ink focus-visible:ring-2 focus-visible:ring-focus",
                  current && "bg-surface text-ink shadow-sm",
                )}
              >
                {t(key)}
              </Link>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}
