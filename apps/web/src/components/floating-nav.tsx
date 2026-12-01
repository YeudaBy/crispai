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
 * Phones and tablets: a floating, centered pill of the main destinations with a raised
 * "new recipe" button in the middle. The active destination sits in a soft indicator pill.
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
          className="group flex min-w-14 flex-col items-center gap-0.5 px-1 py-1 whitespace-nowrap text-[0.7rem] font-semibold text-ink-muted aria-[current=page]:text-ink"
        >
          <span className="flex h-8 w-14 items-center justify-center rounded-full transition-colors group-aria-[current=page]:bg-accent-soft group-aria-[current=page]:text-accent">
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
      className="fixed inset-x-0 bottom-[max(0.75rem,env(safe-area-inset-bottom))] z-30 flex justify-center px-3 lg:hidden print:hidden"
    >
      <ul className="flex items-center gap-1 rounded-full border border-line bg-surface/95 px-2 py-1.5 shadow-[0_8px_30px_-12px_rgb(0_0_0/0.35)] backdrop-blur">
        {start.map(cell)}
        {signedIn && (
          <li>
            <Link
              href="/new"
              aria-label={t("newRecipe")}
              aria-current={path === "/new" ? "page" : undefined}
              className="mx-1 flex size-14 items-center justify-center rounded-[1.25rem] bg-accent text-accent-ink shadow-sm transition-[border-radius] duration-200 hover:rounded-[1.6rem] active:rounded-full"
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
