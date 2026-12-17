import { unwrap, type Schemas } from "@crispai/api-client";
import type { Metadata } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { needsStepUp } from "@/features/staff/form-state";
import { staffGate, stepFor } from "@/features/staff/gate";
import { StaffNav } from "@/features/staff/staff-nav";
import {
  approveVerification,
  rejectVerification,
  revokeVerification,
} from "@/features/staff/verification-actions";
import { VerificationReviewCard } from "@/features/staff/verification-card";
import { accessToken, userApi } from "@/lib/session/server";
import { cn } from "@/lib/utils";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("staff.verifications");
  return { title: t("title"), robots: { index: false } };
}

const QUEUES = ["pending", "approved", "rejected", "revoked", "withdrawn"] as const;
type Queue = (typeof QUEUES)[number];
const PAGE_SIZE = 20;

function href(queue: Queue, page = 1) {
  const params = new URLSearchParams();
  if (queue !== "pending") params.set("queue", queue);
  if (page > 1) params.set("page", String(page));
  const query = params.toString();
  return query ? `/staff/verifications?${query}` : "/staff/verifications";
}

/** Verified badge requests (moderators and up): check the code in the bio, then decide. */
export default async function VerificationsReviewPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const { viewer, mfa } = await staffGate("/staff/verifications");
  const step = stepFor(mfa);
  if (step) redirect(step);

  const params = await searchParams;
  const queue: Queue = (QUEUES as readonly string[]).includes(String(params.queue))
    ? (params.queue as Queue)
    : "pending";
  const page = Math.max(1, Number.parseInt(String(params.page ?? "1"), 10) || 1);
  const t = await getTranslations("staff.verifications");
  const tp = await getTranslations("staff.pages");

  let list: Schemas["AdminVerificationPage"];
  try {
    list = unwrap(
      await userApi(await accessToken()).GET("/v1/admin/verifications", {
        params: { query: { queue, page, page_size: PAGE_SIZE } },
      }),
    );
  } catch (error) {
    if (needsStepUp(error)) redirect("/staff/verify");
    throw error;
  }
  const pages = Math.max(1, Math.ceil(list.total / PAGE_SIZE));
  const pageLink =
    "inline-flex min-h-11 items-center rounded-full px-3 font-medium text-accent hover:bg-secondary hover:text-ink";

  return (
    <div className="mx-auto flex max-w-3xl flex-col gap-6">
      <div className="flex flex-col gap-1">
        <h1 className="text-2xl font-medium">{t("title")}</h1>
        <p className="text-ink-muted">{t("intro")}</p>
      </div>
      <StaffNav role={viewer.role} current="verifications" />

      <nav aria-label={t("title")}>
        <ul className="flex flex-wrap gap-2">
          {QUEUES.map((q) => (
            <li key={q}>
              <Link
                href={href(q)}
                aria-current={q === queue ? "page" : undefined}
                className={cn(
                  "inline-flex min-h-11 items-center rounded-full border border-line px-4 font-medium transition-colors hover:bg-surface-2",
                  q === queue &&
                    "border-primary bg-primary text-primary-foreground hover:bg-primary/90",
                )}
              >
                {t(`queues.${q}`)}
              </Link>
            </li>
          ))}
        </ul>
      </nav>

      {list.items.length === 0 ? (
        <p className="rounded-card border border-dashed border-line p-8 text-center text-ink-muted">
          {t("empty")}
        </p>
      ) : (
        <ul className="flex flex-col gap-4">
          {list.items.map((item) => (
            <li key={item.id}>
              <VerificationReviewCard
                item={item}
                actions={{
                  approve: approveVerification.bind(null, item.id),
                  reject: rejectVerification.bind(null, item.id),
                  revoke: revokeVerification.bind(null, item.user.id),
                }}
              />
            </li>
          ))}
        </ul>
      )}

      {pages > 1 ? (
        <nav aria-label={tp("label")} className="flex items-center justify-between gap-2">
          {page > 1 ? (
            <Link href={href(queue, page - 1)} className={pageLink}>
              {tp("previous")}
            </Link>
          ) : (
            <span />
          )}
          <span className="text-sm text-ink-muted">{tp("of", { page, pages })}</span>
          {page < pages ? (
            <Link href={href(queue, page + 1)} className={pageLink}>
              {tp("next")}
            </Link>
          ) : (
            <span />
          )}
        </nav>
      ) : null}
    </div>
  );
}
