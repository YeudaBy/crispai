"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { useTranslations } from "next-intl";

import { browserApi } from "@/lib/api/browser";

import { ReportButton } from "./report-dialog";
import { useSignIn } from "./use-sign-in";

type Relationship = Schemas["Relationship"];

export function FollowButton({
  userId,
  initial,
  signedIn,
}: {
  userId: string;
  initial: Relationship | null;
  signedIn: boolean;
}) {
  const t = useTranslations("social");
  const router = useRouter();
  const signIn = useSignIn();
  const [rel, setRel] = useState(initial);
  const [busy, setBusy] = useState(false);
  const path = { params: { path: { user_id: userId } } };

  async function run(action: () => Promise<Relationship>) {
    if (!signedIn) return signIn();
    setBusy(true);
    try {
      setRel(await action());
      router.refresh();
    } finally {
      setBusy(false);
    }
  }

  const following = rel?.following ?? false;
  const blocked = rel?.blocked ?? false;
  return (
    <div className="flex flex-wrap items-center gap-2">
      {!blocked && (
        <button
          type="button"
          disabled={busy}
          aria-pressed={following}
          onClick={() =>
            run(async () =>
              unwrap(
                following
                  ? await browserApi.DELETE("/v1/users/{user_id}/follow", path)
                  : await browserApi.POST("/v1/users/{user_id}/follow", path),
              ),
            )
          }
          className={`min-h-11 rounded-full px-6 font-semibold disabled:opacity-60 ${
            following ? "border border-line bg-surface" : "bg-accent text-accent-ink"
          }`}
        >
          {following ? t("following") : t("follow")}
        </button>
      )}
      {signedIn && (
        <button
          type="button"
          disabled={busy}
          onClick={() => {
            if (!blocked && !window.confirm(t("blockConfirm"))) return;
            void run(async () =>
              unwrap(
                blocked
                  ? await browserApi.DELETE("/v1/users/{user_id}/block", path)
                  : await browserApi.POST("/v1/users/{user_id}/block", path),
              ),
            );
          }}
          className="min-h-11 rounded-full px-3 text-sm text-ink-muted hover:bg-surface-2"
        >
          {blocked ? t("unblock") : t("block")}
        </button>
      )}
      <ReportButton targetType="user" targetId={userId} signedIn={signedIn} />
    </div>
  );
}
