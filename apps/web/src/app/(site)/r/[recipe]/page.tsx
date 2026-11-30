import type { Metadata } from "next";
import Image from "next/image";
import { notFound, permanentRedirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { getRecipe } from "@/features/recipe/data";
import { DietBadges } from "@/features/recipe/diet-badges";
import { recipeJsonLd, serializeJsonLd } from "@/features/recipe/jsonld";
import { MetaRow } from "@/features/recipe/meta-row";
import { parseRecipeParam, recipePath } from "@/features/recipe/params";
import { RecipeBody } from "@/features/recipe/recipe-body";
import Link from "next/link";

import { textDirection } from "@/lib/direction";
import { SITE_URL } from "@/lib/env";

type Props = { params: Promise<{ recipe: string }> };

async function load(params: Props["params"]) {
  const { recipe: param } = await params;
  const parsed = parseRecipeParam(param);
  if (!parsed) notFound();
  const recipe = await getRecipe(parsed.id);
  if (!recipe) notFound();
  return { recipe, slug: parsed.slug };
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { recipe } = await load(params);
  return {
    title: recipe.title,
    ...(recipe.description ? { description: recipe.description } : {}),
    alternates: { canonical: recipePath(recipe) },
    openGraph: {
      type: "article",
      title: recipe.title,
      ...(recipe.description ? { description: recipe.description } : {}),
      ...(recipe.cover?.url ? { images: [{ url: recipe.cover.url }] } : {}),
    },
  };
}

export default async function RecipePage({ params }: Props) {
  const { recipe, slug } = await load(params);
  if (slug !== recipe.slug) permanentRedirect(recipePath(recipe));
  const t = await getTranslations("recipe");
  const url = `${SITE_URL}${recipePath(recipe)}`;

  // The page UI is Hebrew; the recipe itself keeps its own language and direction.
  return (
    <article lang={recipe.language} dir={textDirection(recipe.language)}>
      <script
        type="application/ld+json"
        // Serialized safely: serializeJsonLd escapes "<" so the data cannot close the tag.
        dangerouslySetInnerHTML={{ __html: serializeJsonLd(recipeJsonLd(recipe, url)) }}
      />
      <header className="flex flex-col gap-4">
        <h1 className="text-balance text-4xl font-extrabold tracking-tight sm:text-5xl">
          {recipe.title}
        </h1>
        <p className="text-ink-muted">
          <Link
            href={`/@${recipe.author.handle}`}
            className="font-semibold text-accent underline-offset-4 hover:underline"
          >
            {t("by", { name: recipe.author.display_name })}
          </Link>
        </p>
        <MetaRow recipe={recipe} />
        <DietBadges flags={recipe.dietary_flags} />
        {recipe.cover?.url && (
          <Image
            src={recipe.cover.url}
            alt={recipe.cover.alt ?? recipe.title}
            width={recipe.cover.width ?? 1600}
            height={recipe.cover.height ?? 1067}
            priority
            className="max-h-[28rem] w-full rounded-card object-cover"
          />
        )}
        {recipe.description && (
          <p className="max-w-3xl text-pretty text-lg leading-relaxed">{recipe.description}</p>
        )}
      </header>
      <RecipeBody initial={recipe} />
      {recipe.source.url && (
        <p className="mt-10 text-sm text-ink-muted">
          {t("source")}:{" "}
          <a href={recipe.source.url} rel="nofollow ugc noopener" className="underline">
            {recipe.source.name ?? recipe.source.url}
          </a>
        </p>
      )}
    </article>
  );
}
