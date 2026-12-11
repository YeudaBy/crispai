import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { verifyStaffCode } from "@/features/staff/actions";
import { CodeForm } from "@/features/staff/code-form";
import { staffGate } from "@/features/staff/gate";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("staff.verify");
  return { title: t("title"), robots: { index: false } };
}

export default async function StaffVerifyPage() {
  const { mfa } = await staffGate("/staff/verify");
  if (!mfa.enrolled) redirect("/staff/setup");
  if (mfa.verified) redirect("/staff");
  const t = await getTranslations("staff.verify");
  return (
    <div className="mx-auto flex max-w-md flex-col gap-6">
      <div className="flex flex-col gap-2">
        <h1 className="text-2xl font-medium">{t("title")}</h1>
        <p className="text-ink-soft">{t("intro")}</p>
      </div>
      <section className="rounded-card border border-line bg-surface p-6">
        <CodeForm action={verifyStaffCode} submitLabel={t("submit")} />
      </section>
      <p className="text-sm text-ink-muted">{t("lost")}</p>
    </div>
  );
}
