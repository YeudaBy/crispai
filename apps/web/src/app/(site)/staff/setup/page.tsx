import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { confirmTotp, startTotpSetup } from "@/features/staff/actions";
import { staffGate } from "@/features/staff/gate";
import { SetupForm } from "@/features/staff/setup-form";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("staff.setup");
  return { title: t("title"), robots: { index: false } };
}

export default async function StaffSetupPage() {
  const { mfa } = await staffGate("/staff/setup");
  if (mfa.enrolled) redirect(mfa.verified ? "/staff" : "/staff/verify");
  const t = await getTranslations("staff.setup");
  return (
    <div className="mx-auto flex max-w-md flex-col gap-6">
      <div className="flex flex-col gap-2">
        <h1 className="text-2xl font-medium">{t("title")}</h1>
        <p className="text-ink-soft">{t("intro")}</p>
      </div>
      <section className="rounded-card border border-line bg-surface p-6">
        <SetupForm start={startTotpSetup} confirm={confirmTotp} />
      </section>
    </div>
  );
}
