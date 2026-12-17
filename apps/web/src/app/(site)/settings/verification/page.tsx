import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { SettingsNav } from "@/features/settings/settings-nav";
import { requestVerification, withdrawVerification } from "@/features/verification/actions";
import { VerificationPanel } from "@/features/verification/verification-panel";
import { accessToken, getViewer, userApi } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("verification");
  return { title: t("title"), robots: { index: false } };
}

/** Ask for a verified chef or creator badge, and follow the request. */
export default async function VerificationSettingsPage() {
  const me = await getViewer();
  if (!me) redirect("/login?next=/settings/verification");
  const t = await getTranslations("verification");
  const mine = unwrap(await userApi(await accessToken()).GET("/v1/me/verification"));
  return (
    <div className="mx-auto flex max-w-md flex-col gap-6">
      <h1 className="text-2xl font-medium">{t("title")}</h1>
      <SettingsNav />
      <p className="text-ink-muted">{t("intro")}</p>
      <VerificationPanel
        mine={mine}
        actions={{ request: requestVerification, withdraw: withdrawVerification }}
      />
    </div>
  );
}
