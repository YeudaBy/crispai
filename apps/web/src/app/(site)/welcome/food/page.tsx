import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { AuthCard } from "@/features/auth/auth-card";
import { saveFoodPrefsAndContinue, skipFoodPrefs } from "@/features/food-prefs/actions";
import { getAllergens, getFoodPrefs } from "@/features/food-prefs/data";
import { FoodPrefsForm } from "@/features/food-prefs/food-prefs-form";
import { getViewer } from "@/lib/session/server";
import { safeNextPath } from "@/lib/session/origin";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("foodPrefs");
  return { title: t("welcomeTitle"), robots: { index: false } };
}

/**
 * The first sign-up step: what doesn't go on your plate. Skipping saves nothing; the same
 * choices live in settings. Then on to the notifications step.
 */
export default async function WelcomeFoodPage({
  searchParams,
}: {
  searchParams: Promise<{ next?: string }>;
}) {
  const next = safeNextPath((await searchParams).next);
  const me = await getViewer();
  if (!me) redirect(`/login?next=${encodeURIComponent("/welcome/food")}`);
  const [t, allergens, prefs] = await Promise.all([
    getTranslations("foodPrefs"),
    getAllergens(),
    getFoodPrefs(),
  ]);
  const after = `/welcome?next=${encodeURIComponent(next)}`;
  return (
    <AuthCard title={t("welcomeTitle")} subtitle={t("welcomeIntro")}>
      <FoodPrefsForm
        mode="welcome"
        initial={prefs}
        allergens={allergens}
        next={after}
        action={saveFoodPrefsAndContinue}
        skipAction={skipFoodPrefs}
      />
    </AuthCard>
  );
}
