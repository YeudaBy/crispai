import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { FormAlert } from "@/components/form";
import { AuthCard } from "@/features/auth/auth-card";
import { unsubscribe } from "@/features/settings/unsubscribe-actions";
import { UnsubscribeForm } from "@/features/settings/unsubscribe-form";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("unsubscribe");
  // The token is in the URL: keep it out of referrers and search engines.
  return { title: t("metaTitle"), robots: { index: false }, referrer: "no-referrer" };
}

/** Opened from the link at the bottom of a notification or announcement email. */
export default async function UnsubscribePage({
  searchParams,
}: {
  searchParams: Promise<{ token?: string; what?: string }>;
}) {
  const { token, what } = await searchParams;
  const t = await getTranslations("unsubscribe");
  const valid = typeof token === "string" && token.length >= 20 && token.length <= 64;
  return (
    <AuthCard title={t("title")}>
      {valid ? (
        <UnsubscribeForm
          token={token}
          what={what === "announcements" ? "announcements" : "notifications"}
          action={unsubscribe}
        />
      ) : (
        <FormAlert tone="error">
          {t("invalid")}{" "}
          <Link href="/settings#notifications" className="font-medium text-accent hover:text-ink">
            {t("settings")}
          </Link>
        </FormAlert>
      )}
    </AuthCard>
  );
}
