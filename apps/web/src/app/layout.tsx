import "./globals.css";

import type { Metadata, Viewport } from "next";
import { Heebo } from "next/font/google";
import { NextIntlClientProvider } from "next-intl";
import { getTranslations } from "next-intl/server";
import { cookies } from "next/headers";
import type { ReactNode } from "react";

import { Providers } from "@/components/providers";
import { Toaster } from "@/components/ui/sonner";
import { UI_LOCALE } from "@/lib/direction";
import { SITE_URL } from "@/lib/env";
import { baseOpenGraph, robotsFor } from "@/lib/seo";
import { parseTheme, THEME_COOKIE, themeAttribute } from "@/lib/theme";

// Self-hosted at build time by next/font: no requests to Google from the browser.
const heebo = Heebo({
  subsets: ["hebrew", "latin"],
  variable: "--font-heebo",
  display: "swap",
});

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("meta");
  return {
    metadataBase: new URL(SITE_URL),
    title: { default: t("siteName"), template: `%s · ${t("siteName")}` },
    description: t("tagline"),
    applicationName: t("siteName"),
    // Pages that must stay out of search set their own `robots`; this is the site default.
    robots: robotsFor(true),
    openGraph: { ...baseOpenGraph(), title: t("siteName"), description: t("tagline") },
    twitter: { card: "summary_large_image" },
    formatDetection: { telephone: false, address: false, email: false },
  };
}

export const viewport: Viewport = {
  themeColor: [
    { media: "(prefers-color-scheme: light)", color: "#fbfbfa" },
    { media: "(prefers-color-scheme: dark)", color: "#0a0a0a" },
  ],
};

export default async function RootLayout({ children }: { children: ReactNode }) {
  const [t, jar] = await Promise.all([getTranslations("nav"), cookies()]);
  const theme = themeAttribute(parseTheme(jar.get(THEME_COOKIE)?.value));
  return (
    <html lang={UI_LOCALE} dir="rtl" className={heebo.variable} data-theme={theme}>
      <body className="min-h-dvh antialiased">
        <a
          href="#content"
          className="sr-only focus:not-sr-only focus:absolute focus:start-4 focus:top-4 focus:z-50 focus:rounded-lg focus:bg-surface focus:px-4 focus:py-2"
        >
          {t("skipToContent")}
        </a>
        <NextIntlClientProvider>
          <Providers>
            {children}
            <Toaster />
          </Providers>
        </NextIntlClientProvider>
      </body>
    </html>
  );
}
