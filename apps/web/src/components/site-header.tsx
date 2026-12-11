import { unwrap } from "@crispai/api-client";
import Link from "next/link";
import { getTranslations } from "next-intl/server";
import { cookies } from "next/headers";

import { signOut } from "@/features/auth/actions";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";
import { parseTheme, THEME_COOKIE } from "@/lib/theme";

import { MobileMenu } from "./mobile-menu";
import { ThemeMenu } from "./theme-menu";
import {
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
  SettingsIcon,
  UserIcon,
  UserPlusIcon,
} from "@/components/icons";

const navLink =
  "inline-flex min-h-11 items-center gap-1 whitespace-nowrap rounded-card px-3 font-medium text-ink-soft transition-colors hover:bg-surface-2 hover:text-ink";
const menuLink =
  "flex min-h-11 w-full items-center gap-2 rounded-card px-3 text-start font-medium text-ink-soft transition-colors hover:bg-surface-2 hover:text-ink";
const primary =
  "inline-flex min-h-11 items-center gap-1.5 whitespace-nowrap rounded-card bg-accent px-4 font-medium text-accent-ink transition-colors hover:bg-accent/90";

/**
 * Phones and tablets (< lg): logo, new-recipe and notification buttons, and a menu for everything else.
 * Desktop (lg and up): every link inline.
 */
export async function SiteHeader() {
  const [t, viewer, jar] = await Promise.all([getTranslations(), getViewer(), cookies()]);
  const themeMenu = <ThemeMenu initial={parseTheme(jar.get(THEME_COOKIE)?.value)} />;
  const unread = viewer
    ? await serverApi()
        .then((api) => api.GET("/v1/notifications/unread-count"))
        .then(unwrap)
        .then((r) => r.unread)
        .catch(() => 0)
    : 0;
  const sections = [
    { href: "/search", label: t("nav.search"), icon: SearchIcon },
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
      className={`${navLink} relative px-2`}
      aria-label={unread ? t("nav.notificationsCount", { count: unread }) : t("nav.notifications")}
    >
      <BellIcon size={22} />
      {unread > 0 && (
        <span
          aria-hidden
          className="min-w-5 rounded-full bg-accent px-1.5 text-center text-xs text-accent-ink"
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
          className="me-auto shrink-0 font-display text-2xl font-semibold tracking-tight text-ink lg:me-4"
        >
          {t("meta.siteName")}
          <span aria-hidden className="text-accent">
            .
          </span>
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
        <div className="hidden lg:block">{themeMenu}</div>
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
                  className={`${navLink} max-w-40`}
                  aria-label={t("nav.myProfile")}
                >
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
                <Link href="/settings" className={navLink}>
                  {t("nav.settings")}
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
          {themeMenu}
          {viewer ? (
            <>{bell}</>
          ) : (
            <Link href="/login" className={navLink}>
              {t("nav.signIn")}
            </Link>
          )}
          <MobileMenu label={t("nav.menu")}>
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
                    <li>
                      <Link href={`/@${viewer.handle}`} className={menuLink}>
                        <UserIcon />
                        <span className="truncate">{viewer.display_name}</span>
                      </Link>
                    </li>
                    {isStaff ? (
                      <li>
                        <Link href="/staff" className={menuLink}>
                          <FlagIcon /> {t("nav.staff")}
                        </Link>
                      </li>
                    ) : null}
                    <li>
                      <Link href="/settings" className={menuLink}>
                        <SettingsIcon /> {t("nav.settings")}
                      </Link>
                    </li>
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
          </MobileMenu>
        </div>
      </div>
    </header>
  );
}
