import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { NewCollectionForm } from "@/features/collections/new-collection-form";
import { serverApi } from "@/lib/api/server";
import { getViewer } from "@/lib/session/server";
import { EmptyState } from "@/components/empty-state";
import { BookmarkIcon } from "@/components/icons";
import { imageSrc } from "@/lib/media";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("collections");
  return { title: t("title"), robots: { index: false } };
}

export default async function SavedPage() {
  if (!(await getViewer())) redirect("/login?next=/saved");
  const [t, te, api] = await Promise.all([
    getTranslations("collections"),
    getTranslations("emptyStates.saved"),
    serverApi(),
  ]);
  const collections = unwrap(await api.GET("/v1/collections"));
  const empty = collections.every((c) => c.item_count === 0);
  return (
    <div className="flex flex-col gap-6">
      <h1 className="text-2xl font-semibold sm:text-3xl">{t("title")}</h1>
      {empty && <EmptyState art="saved" title={te("title")} body={te("body")} />}
      <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {collections.map((c) => (
          <li key={c.id}>
            <Link
              href={`/collections/${c.id}`}
              className="flex h-full flex-col overflow-hidden rounded-card border border-line bg-surface hover:border-accent"
            >
              <div className="relative aspect-[4/3] bg-surface-2">
                {c.cover?.url ? (
                  <Image
                    src={imageSrc(c.cover, "md")!}
                    alt=""
                    fill
                    sizes="33vw"
                    className="object-cover"
                  />
                ) : (
                  <div className="flex h-full items-center justify-center text-ink-muted">
                    <BookmarkIcon size={40} stroke={1} />
                  </div>
                )}
              </div>
              <div className="flex flex-col gap-1 p-4">
                <span className="text-lg font-medium" dir="auto">
                  {c.is_default ? t("default") : c.name}
                </span>
                <span className="text-sm text-ink-muted">
                  {t("items", { count: c.item_count })} ·{" "}
                  {c.visibility === "public" ? t("public") : t("private")}
                </span>
              </div>
            </Link>
          </li>
        ))}
      </ul>
      <NewCollectionForm />
    </div>
  );
}
