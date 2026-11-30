import type { Metadata } from "next";
import Image from "next/image";
import { notFound, permanentRedirect } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";

import { getRecipe } from "@/features/recipe/data";
import { DietBadges } from "@/features/recipe/diet-badges";
import { recipeJsonLd, serializeJsonLd } from "@/features/recipe/jsonld";
import { MetaRow } from "@/features/recipe/meta-row";
import { parseRecipeParam, recipePath } from "@/features/recipe/params";
import { RecipeBody } from "@/features/recipe/recipe-body";
import { Link } from "@/i18n/navigation";
import { SITE_URL } from "@/lib/env";

type Props = { params: Promise<{ locale: string; recipe: string }> };

async function load(params: Props["params"]) {
  const { locale, recipe: param } = await params;
  const parsed = parseRecipeParam(param);
  if (!parsed) notFound();
  const recipe = await getRecipe(locale, parsed.id);
  if (!recipe) notFound();
  return { locale, recipe, slug: parsed.slug };
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { locale, recipe } = await load(params);
  const path = recipePath(recipe);
  return {
    title: recipe.title,
    ...(recipe.description ? { description: recipe.description } : {}),
    alternates: {
      canonical: `/${locale}${path}`,
      languages: { he: `/he${path}`, en: `/en${path}` },
    },
    openGraph: {
      type: "article",
      title: recipe.title,
      ...(recipe.description ? { description: recipe.description } : {}),
      ...(recipe.cover?.url ? { images: [{ url: recipe.cover.url }] } : {}),
    },
  };
}

export default async function RecipePage({ params }: Props) {
  const { locale, recipe, slug } = await load(params);
  setRequestLocale(locale);
  if (slug !== recipe.slug) permanentRedirect(`/${locale}${recipePath(recipe)}`);
  const t = await getTranslations("recipe");
  const url = `${SITE_URL}/${locale}${recipePath(recipe)}`;

  return (
    <article lang={recipe.language} dir={recipe.language === "he" ? "rtl" : "ltr"}>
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
