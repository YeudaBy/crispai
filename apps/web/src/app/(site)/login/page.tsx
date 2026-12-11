import type { Metadata } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { FormAlert } from "@/components/form";
import { AuthCard } from "@/features/auth/auth-card";
import { SignInForm } from "@/features/auth/sign-in-form";
import { GoogleSignIn } from "@/features/auth/google-sign-in";
import { LegalNote } from "@/features/auth/legal-note";
import { GOOGLE_WEB_CLIENT_ID } from "@/lib/env";
import { safeNextPath } from "@/lib/session/origin";
import { getViewer } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("auth");
  return { title: t("signInTitle"), robots: { index: false } };
}

export default async function LoginPage({
  searchParams,
}: {
  searchParams: Promise<{ next?: string; reset?: string }>;
}) {
  const params = await searchParams;
  const next = safeNextPath(params.next);
  if (await getViewer()) redirect(next);
  const t = await getTranslations("auth");
  const signUpHref = next === "/" ? "/register" : `/register?next=${encodeURIComponent(next)}`;
  return (
    <AuthCard
      title={t("signInTitle")}
      subtitle={t("signInSubtitle")}
      footer={
        <p>
          {t("noAccount")}{" "}
          <Link href={signUpHref} className="font-medium text-accent hover:text-ink">
            {t("submitSignUp")}
          </Link>
        </p>
      }
    >
      {params.reset ? (
        <div className="mb-5">
          <FormAlert tone="success">{t("resetDone")}</FormAlert>
        </div>
      ) : null}
      {GOOGLE_WEB_CLIENT_ID ? (
        <div className="mb-5">
          <GoogleSignIn clientId={GOOGLE_WEB_CLIENT_ID} next={next} context="signin" />
        </div>
      ) : null}
      <SignInForm next={next} />
      <LegalNote />
    </AuthCard>
  );
}
