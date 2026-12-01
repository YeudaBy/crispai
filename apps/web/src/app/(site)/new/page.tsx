import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { NewRecipeForm } from "@/features/editor/new-recipe-form";
import { getViewer } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("editor");
  return { title: t("newTitle"), robots: { index: false } };
}

export default async function NewRecipePage() {
  if (!(await getViewer())) redirect("/login?next=/new");
  const t = await getTranslations("editor");
  return (
    <div className="flex flex-col gap-6">
      <h1 className="text-2xl font-extrabold sm:text-3xl">{t("newTitle")}</h1>
      <NewRecipeForm />
    </div>
  );
}
