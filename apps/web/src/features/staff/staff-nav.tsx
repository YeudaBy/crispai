import type { Me } from "@crispai/api-client";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { cn } from "@/lib/utils";

const ITEMS = [
  { key: "reports", href: "/staff", admin: false },
  { key: "ingredients", href: "/staff/ingredients", admin: false },
  { key: "verifications", href: "/staff/verifications", admin: false },
  { key: "announcements", href: "/staff/announcements", admin: true },
] as const;

/** Tabs between staff screens. Announcements show only for admins (the API checks too). */
export async function StaffNav({
  role,
  current,
}: {
  role: Me["role"];
  current: (typeof ITEMS)[number]["key"];
}) {
  const t = await getTranslations("staff.nav");
  const isAdmin = role === "admin" || role === "super_admin";
  const items = ITEMS.filter((item) => !item.admin || isAdmin);
  if (items.length < 2) return null;
  return (
    <nav aria-label={t("label")}>
      <ul className="flex flex-wrap gap-2 border-b border-line">
        {items.map((item) => (
          <li key={item.key}>
            <Link
              href={item.href}
              aria-current={item.key === current ? "page" : undefined}
              className={cn(
                "inline-flex min-h-11 items-center border-b-2 border-transparent px-3 font-medium text-ink-muted hover:text-ink",
                item.key === current && "border-primary text-ink",
              )}
            >
              {t(item.key)}
            </Link>
          </li>
        ))}
      </ul>
    </nav>
  );
}
