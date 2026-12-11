import type { Metadata } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { ProfileForm } from "@/features/settings/profile-form";
import { SettingsNav } from "@/features/settings/settings-nav";
import { getViewer } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("settings");
  return { title: t("profileTitle"), robots: { index: false } };
}

/** The public profile, for people who share recipes. Account settings are at /settings. */
export default async function ProfileSettingsPage() {
  const me = await getViewer();
  if (!me) redirect("/login?next=/settings/profile");
  const t = await getTranslations("settings");
  return (
    <div className="mx-auto flex max-w-md flex-col gap-6">
      <h1 className="text-2xl font-medium">{t("profileTitle")}</h1>
      <SettingsNav />
      <p className="text-ink-muted">
        {t("profileIntro")}{" "}
        <Link href={`/@${me.handle}`} className="font-medium text-accent hover:text-ink">
          {t("viewProfile")}
        </Link>
      </p>
      <section
        aria-label={t("profileTitle")}
        className="rounded-card border border-line bg-surface p-6"
      >
        <ProfileForm me={me} />
      </section>
    </div>
  );
}
