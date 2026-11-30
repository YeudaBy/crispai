import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";

import { CookingMode } from "@/features/cooking/cooking-mode";
import { getRecipe } from "@/features/recipe/data";
import { parseRecipeParam, recipePath } from "@/features/recipe/params";

type Props = {
  params: Promise<{ locale: string; recipe: string }>;
  searchParams: Promise<{ servings?: string; system?: string }>;
};

async function load({ params, searchParams }: Props) {
  const [{ locale, recipe: param }, query] = await Promise.all([params, searchParams]);
  const parsed = parseRecipeParam(param);
  if (!parsed) notFound();
  const servings =
    query.servings && /^\d{1,3}(\.\d+)?$/.test(query.servings) ? query.servings : null;
  const system = query.system === "metric" || query.system === "imperial" ? query.system : null;
  const recipe = await getRecipe(locale, parsed.id, servings, system);
  if (!recipe) notFound();
  return { locale, recipe };
}

export async function generateMetadata(props: Props): Promise<Metadata> {
  const { locale, recipe } = await load(props);
  const t = await getTranslations({ locale, namespace: "cook" });
  return { title: t("title", { title: recipe.title }), robots: { index: false } };
}

/** Cooking mode: full screen, no site chrome (product-spec §4). */
export default async function CookPage(props: Props) {
  const { locale, recipe } = await load(props);
  setRequestLocale(locale);
  return <CookingMode recipe={recipe} backHref={recipePath(recipe)} />;
}
