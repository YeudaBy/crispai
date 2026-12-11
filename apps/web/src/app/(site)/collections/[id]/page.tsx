import { ApiError, unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { EmptyState } from "@/components/empty-state";
import { CollectionAdmin } from "@/features/collections/collection-admin";
import { RecipeList } from "@/features/discover/recipe-list";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";

type Props = { params: Promise<{ id: string }> };

async function load(params: Props["params"]) {
  const { id } = await params;
  if (!/^[0-9a-f-]{36}$/i.test(id)) notFound();
  const api = await serverApi();
  try {
    const [collection, recipes] = await Promise.all([
      api
        .GET("/v1/collections/{collection_id}", { params: { path: { collection_id: id } } })
        .then(unwrap),
      api
        .GET("/v1/collections/{collection_id}/recipes", {
          params: { path: { collection_id: id }, query: { limit: 24 } },
        })
        .then(unwrap),
    ]);
    return { collection, recipes };
  } catch (error) {
    if (error instanceof ApiError && error.status === 404) notFound();
    throw error;
  }
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { collection } = await load(params);
  return { title: collection.name, robots: { index: collection.visibility === "public" } };
}

export default async function CollectionPage({ params }: Props) {
  const [{ collection, recipes }, viewer, t, te] = await Promise.all([
    load(params),
    getViewer(),
    getTranslations("collections"),
    getTranslations("emptyStates.collection"),
  ]);
  const mine = viewer?.id === collection.owner.id;
  return (
    <div className="flex flex-col gap-6">
      <header className="flex flex-col gap-2">
        <h1 className="text-2xl font-semibold sm:text-3xl" dir="auto">
          {collection.is_default ? t("default") : collection.name}
        </h1>
        <p className="text-ink-muted">
          <Link href={`/@${collection.owner.handle}`} className="font-medium hover:text-accent">
            {collection.owner.display_name}
          </Link>{" "}
          · {t("items", { count: collection.item_count })} ·{" "}
          {collection.visibility === "public" ? t("public") : t("private")}
        </p>
        {collection.description && <p dir="auto">{collection.description}</p>}
        {mine && <CollectionAdmin collection={collection} />}
      </header>
      <RecipeList
        initial={recipes}
        source={{ kind: "collection", id: collection.id }}
        empty={
          <EmptyState art="collection" title={te("title")} body={mine ? te("body") : undefined} />
        }
      />
    </div>
  );
}
