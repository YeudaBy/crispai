import { unwrap } from "@crispai/api-client";
import Link from "next/link";
import { getTranslations } from "next-intl/server";
import { cookies } from "next/headers";

import { signOut } from "@/features/auth/actions";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";
import { parseTheme, THEME_COOKIE } from "@/lib/theme";
import { cn } from "@/lib/utils";

import { buttonVariants } from "./ui/button";

import { BrandMark } from "./brand-mark";
import { MobileMenu } from "./mobile-menu";
import { ThemePicker } from "./theme-picker";
import { UserAvatar } from "./user-avatar";
import {
  ActivityIcon,
  BellIcon,
  BookIcon,
  BookmarkIcon,
  CartIcon,
  FlagIcon,
  HomeIcon,
  LogoutIcon,
  PantryIcon,
  PlusIcon,
  SearchIcon,
  SwipeIcon,
  SettingsIcon,
  UserPlusIcon,
} from "@/components/icons";

const navLink = cn(
  buttonVariants({ variant: "ghost", size: "sm" }),
  "text-base text-ink-soft hover:text-foreground",
);
const menuLink = cn(
  buttonVariants({ variant: "ghost" }),
  "w-full justify-start px-3 text-ink-soft hover:text-foreground",
);
const primary = cn(buttonVariants({ size: "sm" }), "px-4 text-base");

/**
 * Phones and tablets (< lg): logo, new-recipe and notification buttons, and a menu for everything else.
 * Desktop (lg and up): every link inline.
 */
export async function SiteHeader() {
  const [t, viewer, jar] = await Promise.all([getTranslations(), getViewer(), cookies()]);
  const theme = parseTheme(jar.get(THEME_COOKIE)?.value);
  const unread = viewer
    ? await serverApi()
        .then((api) => api.GET("/v1/notifications/unread-count"))
        .then(unwrap)
        .then((r) => r.unread)
        .catch(() => 0)
    : 0;
  const sections = [
    { href: "/search", label: t("nav.search"), icon: SearchIcon },
    { href: "/swipe", label: t("nav.swipe"), icon: SwipeIcon },
    { href: "/feed", label: t("nav.activity"), icon: ActivityIcon },
    { href: "/pantry", label: t("nav.pantry"), icon: PantryIcon },
    ...(viewer
      ? [
          { href: "/kitchen", label: t("nav.kitchen"), icon: BookIcon },
          { href: "/saved", label: t("nav.saved"), icon: BookmarkIcon },
          { href: "/shopping", label: t("nav.shopping"), icon: CartIcon },
        ]
      : []),
  ];
  // Moderators and up see the reports queue. The page and the API check the role again.
  const isStaff = Boolean(viewer && viewer.role !== "member");
  const bell = viewer && (
    <Link
      href="/notifications"
      className={cn(navLink, "relative px-2")}
      aria-label={unread ? t("nav.notificationsCount", { count: unread }) : t("nav.notifications")}
    >
      <BellIcon size={22} />
      {unread > 0 && (
        <span
          aria-hidden
          className="absolute end-0.5 top-0.5 flex h-[1.125rem] min-w-[1.125rem] items-center justify-center rounded-full bg-accent px-1 text-[0.6875rem] leading-none font-semibold text-accent-ink tabular-nums ring-2 ring-bg"
        >
          {unread > 99 ? "99+" : unread}
        </span>
      )}
    </Link>
  );

  return (
    <header className="sticky top-0 z-20 border-b border-line bg-bg/95 backdrop-blur print:hidden">
      <div className="mx-auto flex max-w-6xl items-center gap-2 px-3 py-2 sm:px-4">
        <Link
          href="/"
          dir="ltr"
          className="me-auto flex min-h-11 shrink-0 items-center gap-1.5 rounded-md font-display text-2xl font-semibold tracking-tight text-ink lg:me-4"
        >
          <BrandMark className="size-8" />
          {t("meta.siteName")}
        </Link>

        {/* Tablet and desktop */}
        <nav aria-label={t("nav.main")} className="hidden lg:me-auto lg:block">
          <ul className="flex items-center gap-1">
            {sections.map((s) => (
              <li key={s.href}>
                <Link href={s.href} className={navLink}>
                  {s.label}
                </Link>
              </li>
            ))}
          </ul>
        </nav>
        <nav aria-label={t("nav.account")} className="hidden lg:block">
          {viewer ? (
            <ul className="flex items-center gap-1">
              <li>
                <Link href="/new" className={primary}>
                  <PlusIcon size={18} /> {t("nav.newRecipe")}
                </Link>
              </li>
              <li>{bell}</li>
              <li>
                <Link
                  href={`/@${viewer.handle}`}
                  className={cn(navLink, "max-w-40")}
                  aria-label={t("nav.myProfile")}
                >
                  <UserAvatar user={viewer} className="size-7" />
                  <span className="truncate">{viewer.display_name}</span>
                </Link>
              </li>
              {isStaff ? (
                <li>
                  <Link href="/staff" className={navLink}>
                    {t("nav.staff")}
                  </Link>
                </li>
              ) : null}
              <li>
                <Link
                  href="/settings"
                  className={cn(navLink, "px-2")}
                  aria-label={t("nav.settings")}
                  title={t("nav.settings")}
                >
                  <SettingsIcon size={22} />
                </Link>
              </li>
              <li>
                <form action={signOut}>
                  <button type="submit" className={navLink}>
                    {t("nav.signOut")}
                  </button>
                </form>
              </li>
            </ul>
          ) : (
            <ul className="flex items-center gap-1">
              <li>
                <Link href="/login" className={navLink}>
                  {t("nav.signIn")}
                </Link>
              </li>
              <li>
                <Link href="/register" className={primary}>
                  {t("nav.signUp")}
                </Link>
              </li>
            </ul>
          )}
        </nav>

        {/* Phones and tablets */}
        <div className="flex items-center gap-1 lg:hidden">
          {viewer ? (
            <>{bell}</>
          ) : (
            <Link href="/login" className={navLink}>
              {t("nav.signIn")}
            </Link>
          )}
          <MobileMenu
            label={t("nav.menu")}
            title={t("nav.menu")}
            footer={
              viewer && (
                <nav aria-label={t("nav.account")} className="flex items-center gap-1">
                  <Link
                    href={`/@${viewer.handle}`}
                    aria-label={t("nav.myProfile")}
                    className="flex min-h-12 min-w-0 flex-1 items-center gap-3 rounded-lg px-2 outline-none hover:bg-secondary focus-visible:ring-2 focus-visible:ring-ring"
                  >
                    <UserAvatar user={viewer} className="size-10" />
                    <span className="flex min-w-0 flex-col">
                      <span className="truncate font-medium">{viewer.display_name}</span>
                      <span className="truncate text-sm text-muted-foreground" dir="ltr">
                        @{viewer.handle}
                      </span>
                    </span>
                  </Link>
                  <Link
                    href="/settings"
                    aria-label={t("nav.settings")}
                    title={t("nav.settings")}
                    className="flex size-12 shrink-0 items-center justify-center rounded-full text-muted-foreground outline-none hover:bg-secondary hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
                  >
                    <SettingsIcon size={24} />
                  </Link>
                </nav>
              )
            }
          >
            <nav aria-label={t("nav.main")}>
              <ul className="flex flex-col">
                <li>
                  <Link href="/" className={menuLink}>
                    <HomeIcon /> {t("nav.home")}
                  </Link>
                </li>
                {sections.map((s) => (
                  <li key={s.href}>
                    <Link href={s.href} className={menuLink}>
                      <s.icon /> {s.label}
                    </Link>
                  </li>
                ))}
                <li aria-hidden className="my-1 border-t border-line" />
                {viewer ? (
                  <>
                    {isStaff ? (
                      <li>
                        <Link href="/staff" className={menuLink}>
                          <FlagIcon /> {t("nav.staff")}
                        </Link>
                      </li>
                    ) : null}
                    <li>
                      <form action={signOut}>
                        <button type="submit" className={menuLink}>
                          <LogoutIcon /> {t("nav.signOut")}
                        </button>
                      </form>
                    </li>
                  </>
                ) : (
                  <li>
                    <Link href="/register" className={menuLink}>
                      <UserPlusIcon /> {t("nav.signUp")}
                    </Link>
                  </li>
                )}
              </ul>
            </nav>
            <ThemePicker
              initial={theme}
              className="mt-2 justify-between border-t border-border px-3 pt-3"
            />
          </MobileMenu>
        </div>
      </div>
    </header>
  );
}
