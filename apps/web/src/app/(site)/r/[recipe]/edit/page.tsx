import { ApiError, unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import { notFound, redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { getTaxonomy } from "@/features/discover/taxonomy";
import { RecipeEditor } from "@/features/editor/editor";
import { parseRecipeParam } from "@/features/recipe/params";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";

type Props = { params: Promise<{ recipe: string }> };

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("editor");
  return { title: t("editTitle"), robots: { index: false } };
}

export default async function EditRecipePage({ params }: Props) {
  const { recipe: param } = await params;
  const parsed = parseRecipeParam(param);
  if (!parsed) notFound();
  const viewer = await getViewer();
  if (!viewer) redirect(`/login?next=${encodeURIComponent(`/r/${parsed.id}/edit`)}`);
  const api = await serverApi();
  let recipe;
  try {
    // The editor works on the recipe as written: no unit conversion.
    recipe = unwrap(
      await api.GET("/v1/recipes/{recipe_id}", {
        params: { path: { recipe_id: parsed.id }, query: {} },
      }),
    );
  } catch (error) {
    if (error instanceof ApiError && error.status === 404) notFound();
    throw error;
  }
  if (!recipe.viewer.can_edit) notFound();
  const taxonomy = await getTaxonomy();
  return (
    <RecipeEditor
      key={recipe.id}
      initial={recipe}
      taxonomy={taxonomy}
      emailVerified={viewer.email_verified}
    />
  );
}
