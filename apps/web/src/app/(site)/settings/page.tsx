import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { ALL_ON } from "@/features/settings/notification-settings";
import { NotificationsForm } from "@/features/settings/notifications-form";
import { SettingsForm } from "@/features/settings/settings-form";
import { saveNotificationSettings, signOutEverywhere } from "@/features/settings/actions";
import { DeleteAccount } from "@/features/settings/delete-account";
import { accessToken, getViewer, userApi } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("settings");
  return { title: t("title"), robots: { index: false } };
}

export default async function SettingsPage() {
  const me = await getViewer();
  if (!me) redirect("/login?next=/settings");
  const t = await getTranslations("settings");
  // Falls back to the defaults (everything on) if the settings cannot be read.
  const { data: notifications = ALL_ON } = await userApi(await accessToken())
    .GET("/v1/notifications/settings")
    .catch(() => ({ data: undefined }));
  return (
    <div className="mx-auto flex max-w-md flex-col gap-8">
      <h1 className="text-2xl font-medium">{t("title")}</h1>
      <section
        aria-labelledby="settings-profile"
        className="rounded-card border border-line bg-surface p-6"
      >
        <h2 id="settings-profile" className="sr-only">
          {t("profile")}
        </h2>
        <SettingsForm me={me} />
      </section>
      <section
        aria-labelledby="settings-notifications"
        className="rounded-card border border-line bg-surface p-6"
      >
        <h2 id="settings-notifications" className="sr-only">
          {t("notifications")}
        </h2>
        <NotificationsForm settings={notifications} action={saveNotificationSettings} />
      </section>
      <section aria-labelledby="settings-account" className="flex flex-col gap-3">
        <h2 id="settings-account" className="text-lg font-medium">
          {t("account")}
        </h2>
        <p className="text-ink-muted">
          {t("emailLabel")}: <bdi dir="ltr">{me.email}</bdi>
        </p>
        <form action={signOutEverywhere}>
          <button
            type="submit"
            className="min-h-11 rounded-card border border-line px-5 font-medium hover:bg-surface-2"
          >
            {t("signOutEverywhere")}
          </button>
        </form>
        <DeleteAccount />
      </section>
    </div>
  );
}
