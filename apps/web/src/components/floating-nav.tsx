"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";

import { cn } from "@/lib/utils";

import {
  BookmarkFilledIcon,
  BookmarkIcon,
  CartFilledIcon,
  CartIcon,
  HomeFilledIcon,
  HomeIcon,
  NewRecipeFilledIcon,
  NewRecipeIcon,
  PantryFilledIcon,
  PantryIcon,
  SearchFilledIcon,
  SearchIcon,
  UserFilledIcon,
  UserIcon,
} from "./icons";

type Item = { href: string; label: string; icon: typeof HomeIcon; activeIcon: typeof HomeIcon };

/**
 * Phones and tablets: a floating pill of the main destinations, the same bar as the Android
 * app. Inactive destinations show only their icon (the label is still their accessible name);
 * the active one fills its icon and grows a soft accent pill with its label. Hidden on desktop
 * (the header holds every link there) and where a screen has its own bottom bar (the editor
 * and the recipe page).
 */
export function FloatingNav({ signedIn }: { signedIn: boolean }) {
  const t = useTranslations("nav");
  const path = usePathname();
  // The editor and the recipe page have their own bottom bars.
  if (path.endsWith("/edit") || /^\/r\/[^/]+$/.test(path)) return null;

  const items: Item[] = signedIn
    ? [
        { href: "/", label: t("home"), icon: HomeIcon, activeIcon: HomeFilledIcon },
        { href: "/search", label: t("search"), icon: SearchIcon, activeIcon: SearchFilledIcon },
        {
          href: "/new",
          label: t("newRecipe"),
          icon: NewRecipeIcon,
          activeIcon: NewRecipeFilledIcon,
        },
        { href: "/saved", label: t("saved"), icon: BookmarkIcon, activeIcon: BookmarkFilledIcon },
        {
          href: "/shopping",
          label: t("shoppingShort"),
          icon: CartIcon,
          activeIcon: CartFilledIcon,
        },
      ]
    : [
        { href: "/", label: t("home"), icon: HomeIcon, activeIcon: HomeFilledIcon },
        { href: "/search", label: t("search"), icon: SearchIcon, activeIcon: SearchFilledIcon },
        { href: "/pantry", label: t("pantry"), icon: PantryIcon, activeIcon: PantryFilledIcon },
        { href: "/login", label: t("signIn"), icon: UserIcon, activeIcon: UserFilledIcon },
      ];
  const isActive = (href: string) => (href === "/" ? path === "/" : path.startsWith(href));

  return (
    <nav
      aria-label={t("main")}
      className="pointer-events-none fixed inset-x-0 bottom-0 z-30 flex justify-center px-2 pb-[calc(0.75rem+env(safe-area-inset-bottom))] lg:hidden print:hidden"
    >
      <ul className="pointer-events-auto flex items-center rounded-full border border-border bg-card/95 p-1.5 shadow-lg shadow-black/20 backdrop-blur">
        {items.map((item) => {
          const active = isActive(item.href);
          const Icon = active ? item.activeIcon : item.icon;
          return (
            <li key={item.href}>
              <Link
                href={item.href}
                aria-label={active ? undefined : item.label}
                aria-current={active ? "page" : undefined}
                className={cn(
                  "flex min-h-12 min-w-12 items-center justify-center gap-2 rounded-2xl px-3 text-sm font-medium whitespace-nowrap text-muted-foreground transition-all duration-200 ease-[cubic-bezier(0.2,0.8,0.2,1)] outline-none hover:bg-secondary hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring motion-reduce:transition-none",
                  active &&
                    "rounded-full bg-accent-soft px-3.5 text-primary hover:bg-accent-soft hover:text-primary",
                )}
              >
                <Icon size={24} />
                {active && <span>{item.label}</span>}
              </Link>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}
