import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { needsStepUp } from "@/features/staff/form-state";
import { staffGate, stepFor } from "@/features/staff/gate";
import { approveIngredient, rejectIngredient } from "@/features/staff/ingredient-actions";
import { IngredientReviewCard } from "@/features/staff/ingredient-card";
import { StaffNav } from "@/features/staff/staff-nav";
import { accessToken, userApi } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("staff.ingredients");
  return { title: t("title"), robots: { index: false } };
}

/** Ingredients authors added (moderators and up): add each to the catalog, or turn it down. */
export default async function IngredientsReviewPage() {
  const { viewer, mfa } = await staffGate("/staff/ingredients");
  const step = stepFor(mfa);
  if (step) redirect(step);

  const api = userApi(await accessToken());
  let queue, categories;
  try {
    [queue, categories] = await Promise.all([
      api.GET("/v1/admin/ingredients").then(unwrap),
      api.GET("/v1/ingredients/categories").then(unwrap),
    ]);
  } catch (error) {
    if (needsStepUp(error)) redirect("/staff/verify");
    throw error;
  }
  const t = await getTranslations("staff.ingredients");

  return (
    <div className="mx-auto flex max-w-3xl flex-col gap-6">
      <div className="flex flex-col gap-1">
        <h1 className="text-2xl font-medium">{t("title")}</h1>
        <p className="text-ink-muted">{t("intro")}</p>
      </div>
      <StaffNav role={viewer.role} current="ingredients" />
      {queue.length === 0 ? (
        <p className="rounded-card border border-dashed border-line p-8 text-center text-ink-muted">
          {t("empty")}
        </p>
      ) : (
        <ul className="flex flex-col gap-4">
          {queue.map((suggestion) => (
            <li key={suggestion.id}>
              <IngredientReviewCard
                suggestion={suggestion}
                categories={categories}
                actions={{
                  approve: approveIngredient.bind(null, suggestion.id),
                  reject: rejectIngredient.bind(null, suggestion.id),
                }}
              />
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
