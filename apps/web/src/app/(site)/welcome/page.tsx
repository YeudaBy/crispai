import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { AuthCard } from "@/features/auth/auth-card";
import { saveWelcome } from "@/features/welcome/actions";
import { WelcomeForm } from "@/features/welcome/welcome-form";
import { getViewer } from "@/lib/session/server";
import { safeNextPath } from "@/lib/session/origin";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("welcome");
  return { title: t("metaTitle"), robots: { index: false } };
}

/** Right after sign-up: a few choices about notifications and activity. Skipping keeps defaults. */
export default async function WelcomePage({
  searchParams,
}: {
  searchParams: Promise<{ next?: string }>;
}) {
  const next = safeNextPath((await searchParams).next);
  const me = await getViewer();
  if (!me) redirect(`/login?next=${encodeURIComponent("/welcome")}`);
  const t = await getTranslations("welcome");
  return (
    <AuthCard title={t("title")} subtitle={t("intro")}>
      <WelcomeForm next={next} visibility={me.activity_visibility} action={saveWelcome} />
    </AuthCard>
  );
}
