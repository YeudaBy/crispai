"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";

import { cn } from "@/lib/utils";

const TABS = [
  { href: "/settings", key: "accountTab" },
  { href: "/settings/profile", key: "profileTab" },
  { href: "/settings/food", key: "foodTab" },
] as const;

/** Tabs between account settings, the public profile and food preferences. */
export function SettingsNav() {
  const t = useTranslations("settings");
  const path = usePathname();
  return (
    <nav aria-label={t("title")}>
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
