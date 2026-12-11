"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";

import {
  BookmarkIcon,
  CartIcon,
  HomeIcon,
  PantryIcon,
  PlusIcon,
  SearchIcon,
  UserIcon,
} from "./icons";

type Item = { href: string; label: string; icon: typeof HomeIcon };

/**
 * Phones and tablets: a bottom bar of the main destinations, docked above the safe area, with
 * the "new recipe" button in the middle. The active destination is drawn in the accent colour.
 * Hidden on desktop (the header holds every link there) and where a screen has its own bottom
 * bar (the editor).
 */
export function FloatingNav({ signedIn }: { signedIn: boolean }) {
  const t = useTranslations("nav");
  const path = usePathname();
  if (path.endsWith("/edit")) return null;

  const start: Item[] = [
    { href: "/", label: t("home"), icon: HomeIcon },
    { href: "/search", label: t("search"), icon: SearchIcon },
  ];
  const end: Item[] = signedIn
    ? [
        { href: "/saved", label: t("saved"), icon: BookmarkIcon },
        { href: "/shopping", label: t("shoppingShort"), icon: CartIcon },
      ]
    : [
        { href: "/pantry", label: t("pantry"), icon: PantryIcon },
        { href: "/login", label: t("signIn"), icon: UserIcon },
      ];
  const isActive = (href: string) => (href === "/" ? path === "/" : path.startsWith(href));

  const cell = (item: Item) => {
    const active = isActive(item.href);
    return (
      <li key={item.href}>
        <Link
          href={item.href}
          aria-current={active ? "page" : undefined}
          className="group flex min-h-11 min-w-14 flex-col items-center justify-center gap-0.5 px-1 text-[0.7rem] font-medium whitespace-nowrap text-ink-muted transition-colors hover:text-ink aria-[current=page]:text-accent"
        >
          <span className="flex h-7 items-center justify-center">
            <item.icon size={22} />
          </span>
          {item.label}
        </Link>
      </li>
    );
  };

  return (
    <nav
      aria-label={t("main")}
      className="fixed inset-x-0 bottom-0 z-30 border-t border-line bg-bg/95 pb-[env(safe-area-inset-bottom)] backdrop-blur lg:hidden print:hidden"
    >
      <ul className="mx-auto flex max-w-md items-center justify-around px-2 py-1">
        {start.map(cell)}
        {signedIn && (
          <li>
            <Link
              href="/new"
              aria-label={t("newRecipe")}
              aria-current={path === "/new" ? "page" : undefined}
              className="mx-1 flex size-12 items-center justify-center rounded-card bg-accent text-accent-ink transition-colors hover:bg-accent/90"
            >
              <PlusIcon size={26} />
            </Link>
          </li>
        )}
        {end.map(cell)}
      </ul>
    </nav>
  );
}
