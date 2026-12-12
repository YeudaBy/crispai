import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { DEFAULTS } from "@/features/settings/notification-settings";
import { NotificationsForm } from "@/features/settings/notifications-form";
import { PasswordForm } from "@/features/settings/password-form";
import { SettingsNav } from "@/features/settings/settings-nav";
import { UnitsForm } from "@/features/settings/units-form";
import { ActivityVisibilityForm } from "@/features/settings/activity-visibility-form";
import {
  saveActivityVisibility,
  saveNotificationSettings,
  signOutEverywhere,
} from "@/features/settings/actions";
import { DeleteAccount } from "@/features/settings/delete-account";
import { accessToken, getViewer, userApi } from "@/lib/session/server";
import { Button } from "@/components/ui/button";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("settings");
  return { title: t("title"), robots: { index: false } };
}

const card = "flex flex-col gap-4 rounded-card border border-line bg-surface p-6";

/** Account settings, for everyone: sign-in, units, notifications, and closing the account. */
export default async function SettingsPage() {
  const me = await getViewer();
  if (!me) redirect("/login?next=/settings");
  const t = await getTranslations("settings");
  // Falls back to the defaults if the settings cannot be read.
  const { data: notifications = DEFAULTS } = await userApi(await accessToken())
    .GET("/v1/notifications/settings")
    .catch(() => ({ data: undefined }));
  const hasPassword = me.sign_in_methods.includes("password");
  const methods = me.sign_in_methods.map((method) => t(`methods.${method}`));
  return (
    <div className="mx-auto flex max-w-md flex-col gap-6">
      <h1 className="text-2xl font-medium">{t("title")}</h1>
      <SettingsNav />

      <section aria-labelledby="settings-sign-in" className={card}>
        <h2 id="settings-sign-in" className="text-lg font-medium">
          {t("signIn")}
        </h2>
        <dl className="flex flex-col gap-3">
          <div className="flex flex-col gap-0.5">
            <dt className="text-sm text-ink-muted">{t("emailLabel")}</dt>
            <dd>
              <bdi dir="ltr">{me.email}</bdi>
            </dd>
          </div>
          {methods.length > 0 && (
            <div className="flex flex-col gap-0.5">
              <dt className="text-sm text-ink-muted">{t("signInWith")}</dt>
              <dd>{methods.join(" · ")}</dd>
            </div>
          )}
        </dl>
        {hasPassword ? (
          <details className="group border-t border-line pt-4">
            <summary className="flex min-h-11 cursor-pointer list-none items-center font-medium text-accent">
              {t("changePassword")}
            </summary>
            <div className="pt-3">
              <PasswordForm />
            </div>
          </details>
        ) : (
          <p className="border-t border-line pt-4 text-sm text-ink-muted">{t("noPassword")}</p>
        )}
      </section>

      <section className={card}>
        <UnitsForm system={me.measurement_system} />
      </section>

      <section id="activity" className={card}>
        <ActivityVisibilityForm value={me.activity_visibility} action={saveActivityVisibility} />
      </section>

      <section id="notifications" aria-labelledby="settings-notifications" className={card}>
        <h2 id="settings-notifications" className="sr-only">
          {t("notifications")}
        </h2>
        <NotificationsForm settings={notifications} action={saveNotificationSettings} />
      </section>

      <section aria-labelledby="settings-account" className="flex flex-col gap-3">
        <h2 id="settings-account" className="text-lg font-medium">
          {t("account")}
        </h2>
        <form action={signOutEverywhere}>
          <Button type="submit" variant="outline" className="self-start">
            {t("signOutEverywhere")}
          </Button>
        </form>
        <DeleteAccount />
      </section>
    </div>
  );
}
