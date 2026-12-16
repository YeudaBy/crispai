import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { saveFoodPrefs } from "@/features/food-prefs/actions";
import { getAllergens, getFoodPrefs } from "@/features/food-prefs/data";
import { FoodPrefsForm } from "@/features/food-prefs/food-prefs-form";
import { SettingsNav } from "@/features/settings/settings-nav";
import { getViewer } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("foodPrefs");
  return { title: t("settingsTitle"), robots: { index: false } };
}

/** Food and preferences: the sign-up step's choices, plus whether to hide what doesn't fit. */
export default async function FoodSettingsPage() {
  const me = await getViewer();
  if (!me) redirect("/login?next=/settings/food");
  const [t, ts, allergens, prefs] = await Promise.all([
    getTranslations("foodPrefs"),
    getTranslations("settings"),
    getAllergens(),
    getFoodPrefs(),
  ]);
  return (
    <div className="mx-auto flex max-w-md flex-col gap-6">
      <h1 className="text-2xl font-medium">{ts("title")}</h1>
      <SettingsNav />
      <section className="flex flex-col gap-4 rounded-card border border-line bg-surface p-6">
        <div className="flex flex-col gap-1">
          <h2 className="text-lg font-medium">{t("settingsTitle")}</h2>
          <p className="text-sm text-ink-muted">{t("settingsIntro")}</p>
        </div>
        <FoodPrefsForm
          mode="settings"
          initial={prefs}
          allergens={allergens}
          action={saveFoodPrefs}
        />
      </section>
    </div>
  );
}
