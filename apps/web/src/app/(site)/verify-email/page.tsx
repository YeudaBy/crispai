import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { FormAlert } from "@/components/form";
import { AuthCard } from "@/features/auth/auth-card";
import { userApi } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("auth");
  return { title: t("verifyTitle"), robots: { index: false }, referrer: "no-referrer" };
}

/** Confirms the address on open: the link itself is the proof, and it is single-use. */
async function verify(token: string | undefined): Promise<boolean> {
  if (!token || token.length < 20 || token.length > 200) return false;
  try {
    const { response } = await userApi(undefined).POST("/v1/auth/verify-email", {
      body: { token },
    });
    return response.ok;
  } catch {
    return false;
  }
}

export default async function VerifyEmailPage({
  searchParams,
}: {
  searchParams: Promise<{ token?: string }>;
}) {
  const ok = await verify((await searchParams).token);
  const t = await getTranslations("auth");
  return (
    <AuthCard
      title={t("verifyTitle")}
      footer={
        <Link href="/" className="font-medium text-accent hover:text-ink">
          {t("backHome")}
        </Link>
      }
    >
      <FormAlert tone={ok ? "success" : "error"}>
        {ok ? t("verifyDone") : t("verifyFailed")}
      </FormAlert>
    </AuthCard>
  );
}
