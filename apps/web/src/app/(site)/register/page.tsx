import type { Metadata } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { AuthCard } from "@/features/auth/auth-card";
import { SignUpForm } from "@/features/auth/sign-up-form";
import { GoogleSignIn } from "@/features/auth/google-sign-in";
import { LegalNote } from "@/features/auth/legal-note";
import { GOOGLE_WEB_CLIENT_ID } from "@/lib/env";
import { safeNextPath } from "@/lib/session/origin";
import { getViewer } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("auth");
  return { title: t("signUpTitle"), robots: { index: false } };
}

export default async function RegisterPage({
  searchParams,
}: {
  searchParams: Promise<{ next?: string }>;
}) {
  const next = safeNextPath((await searchParams).next);
  if (await getViewer()) redirect(next);
  const t = await getTranslations("auth");
  const signInHref = next === "/" ? "/login" : `/login?next=${encodeURIComponent(next)}`;
  return (
    <AuthCard
      title={t("signUpTitle")}
      subtitle={t("signUpSubtitle")}
      footer={
        <p>
          {t("haveAccount")}{" "}
          <Link href={signInHref} className="font-medium text-accent hover:text-ink">
            {t("submitSignIn")}
          </Link>
        </p>
      }
    >
      {GOOGLE_WEB_CLIENT_ID ? (
        <div className="mb-5">
          <GoogleSignIn clientId={GOOGLE_WEB_CLIENT_ID} next={next} context="signup" />
        </div>
      ) : null}
      <SignUpForm next={next} />
      <LegalNote />
    </AuthCard>
  );
}
