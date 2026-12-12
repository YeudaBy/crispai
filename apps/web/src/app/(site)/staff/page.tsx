import { unwrap, type Schemas } from "@crispai/api-client";
import type { Metadata } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";

import { claimReport, decideReport, restoreContent } from "@/features/staff/actions";
import { needsStepUp } from "@/features/staff/form-state";
import { staffGate, stepFor } from "@/features/staff/gate";
import { ReportCard } from "@/features/staff/report-card";
import { StaffNav } from "@/features/staff/staff-nav";
import { accessToken, userApi } from "@/lib/session/server";
import { cn } from "@/lib/utils";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("staff");
  return { title: t("title"), robots: { index: false } };
}

const QUEUES = ["active", "actioned", "dismissed"] as const;
type Queue = (typeof QUEUES)[number];
const PAGE_SIZE = 20;

function pick<T extends string>(value: unknown, options: readonly T[], fallback: T): T {
  return typeof value === "string" && (options as readonly string[]).includes(value)
    ? (value as T)
    : fallback;
}

function href(queue: Queue, page = 1) {
  const params = new URLSearchParams();
  if (queue !== "active") params.set("queue", queue);
  if (page > 1) params.set("page", String(page));
  const query = params.toString();
  return query ? `/staff?${query}` : "/staff";
}

export default async function StaffPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const { viewer, mfa } = await staffGate("/staff");
  const step = stepFor(mfa);
  if (step) redirect(step);

  const params = await searchParams;
  const queue = pick(params.queue, QUEUES, "active");
  const page = Math.max(1, Number.parseInt(String(params.page ?? "1"), 10) || 1);
  const t = await getTranslations("staff");

  let reports: Schemas["AdminReportPage"];
  try {
    reports = unwrap(
      await userApi(await accessToken()).GET("/v1/admin/reports", {
        params: { query: { queue, page, page_size: PAGE_SIZE } },
      }),
    );
  } catch (error) {
    if (needsStepUp(error)) redirect("/staff/verify");
    throw error;
  }
  const pages = Math.max(1, Math.ceil(reports.total / PAGE_SIZE));

  return (
    <div className="mx-auto flex max-w-3xl flex-col gap-6">
      <div className="flex flex-col gap-1">
        <h1 className="text-2xl font-medium">{t("title")}</h1>
        <p className="text-ink-muted">{t("count", { count: reports.total })}</p>
      </div>
      <StaffNav role={viewer.role} current="reports" />

      <nav aria-label={t("queues.label")}>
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

      {reports.items.length === 0 ? (
        <p className="rounded-card border border-dashed border-line p-8 text-center text-ink-muted">
          {queue === "active" ? t("empty.active") : t("empty.other")}
        </p>
      ) : (
        <ul className="flex flex-col gap-4">
          {reports.items.map((report) => (
            <li key={report.id}>
              <ReportCard
                report={report}
                actions={{
                  claim: claimReport.bind(null, report.id),
                  decide: decideReport.bind(null, report.id),
                  restore: restoreContent.bind(null, {
                    type: report.target.type,
                    id: report.target.id,
                  }),
                }}
              />
            </li>
          ))}
        </ul>
      )}

      {pages > 1 ? (
        <nav aria-label={t("pages.label")} className="flex items-center justify-between gap-2">
          {page > 1 ? (
            <Link
              href={href(queue, page - 1)}
              className="inline-flex min-h-11 items-center rounded-full px-3 font-medium text-accent hover:bg-secondary hover:text-ink"
            >
              {t("pages.previous")}
            </Link>
          ) : (
            <span />
          )}
          <span className="text-sm text-ink-muted">{t("pages.of", { page, pages })}</span>
          {page < pages ? (
            <Link
              href={href(queue, page + 1)}
              className="inline-flex min-h-11 items-center rounded-full px-3 font-medium text-accent hover:bg-secondary hover:text-ink"
            >
              {t("pages.next")}
            </Link>
          ) : (
            <span />
          )}
        </nav>
      ) : null}
    </div>
  );
}
