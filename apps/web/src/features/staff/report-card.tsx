"use client";

import type { Schemas } from "@crispai/api-client";
import Link from "next/link";
import { useFormatter, useTranslations } from "next-intl";
import { useActionState, useId } from "react";
import { useFormStatus } from "react-dom";

import { ActionToast } from "@/components/form";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { type FormState, IDLE } from "@/features/auth/form-state";

type Report = Schemas["AdminReport"];
type FormAction = (previous: FormState, form: FormData) => Promise<FormState>;

export interface ReportActions {
  claim: () => Promise<FormState>;
  decide: FormAction;
  restore: FormAction;
}

/** Where to look at the reported content. Comments and posts live on their recipe's page. */
export function contentHref(target: Report["target"]): string | null {
  if (!target.available) return null;
  if (target.type === "user") return target.author ? `/@${target.author.handle}` : null;
  return target.recipe_id ? `/r/${target.recipe_id}` : null;
}

function useOutcome(state: FormState) {
  const t = useTranslations("staff");
  return {
    error: state.error ? t(`errors.${state.error}`) : null,
    success: state.status === "done" && state.values?.done ? t(`done.${state.values.done}`) : null,
  };
}

function PendingButton(props: Parameters<typeof Button>[0]) {
  const { pending } = useFormStatus();
  return <Button {...props} disabled={pending} aria-disabled={pending} />;
}

function ClaimForm({ claim }: { claim: ReportActions["claim"] }) {
  const t = useTranslations("staff");
  const [state, action] = useActionState(claim, IDLE);
  return (
    <form action={action}>
      <ActionToast state={state} {...useOutcome(state)} />
      <PendingButton type="submit" variant="outline" size="sm">
        {t("report.claim")}
      </PendingButton>
    </form>
  );
}

function DecisionForm({ report, decide }: { report: Report; decide: FormAction }) {
  const t = useTranslations("staff");
  const id = useId();
  const [state, action] = useActionState(decide, IDLE);
  const noteError = state.fields?.note;
  const canHide = report.target.type !== "user" && report.target.available;
  return (
    <form action={action} className="flex flex-col gap-3" noValidate>
      <ActionToast state={state} {...useOutcome(state)} />
      <div className="flex flex-col gap-1.5">
        <Label htmlFor={id}>{t("report.note")}</Label>
        <Textarea
          id={id}
          name="note"
          maxLength={1000}
          className="min-h-20 text-base"
          aria-invalid={noteError ? true : undefined}
          aria-describedby={`${id}-${noteError ? "error" : "hint"}`}
        />
        {noteError ? (
          <p id={`${id}-error`} className="text-sm font-medium text-danger">
            {t(`errors.${noteError}`)}
          </p>
        ) : (
          <p id={`${id}-hint`} className="text-sm text-ink-muted">
            {t("report.noteHint")}
          </p>
        )}
      </div>
      <div className="flex flex-wrap gap-2">
        {canHide ? (
          <PendingButton type="submit" name="decision" value="hide" variant="destructive">
            {t("report.hide")}
          </PendingButton>
        ) : null}
        <PendingButton type="submit" name="decision" value="keep" variant="outline">
          {t("report.keep")}
        </PendingButton>
        <PendingButton type="submit" name="decision" value="dismiss" variant="ghost">
          {t("report.dismiss")}
        </PendingButton>
      </div>
    </form>
  );
}

function RestoreForm({ restore }: { restore: FormAction }) {
  const t = useTranslations("staff");
  const id = useId();
  const [state, action] = useActionState(restore, IDLE);
  const reasonError = state.fields?.reason;
  return (
    <form action={action} className="flex flex-col gap-2 border-t border-line pt-4" noValidate>
      <ActionToast state={state} {...useOutcome(state)} />
      <Label htmlFor={id}>{t("report.restoreReason")}</Label>
      <div className="flex flex-wrap gap-2">
        <Input
          id={id}
          name="reason"
          maxLength={1000}
          className="min-w-0 flex-1 text-base"
          aria-invalid={reasonError ? true : undefined}
          aria-describedby={reasonError ? `${id}-error` : undefined}
        />
        <PendingButton type="submit" variant="outline">
          {t("report.restore")}
        </PendingButton>
      </div>
      {reasonError ? (
        <p id={`${id}-error`} className="text-sm font-medium text-danger">
          {t(`errors.${reasonError}`)}
        </p>
      ) : null}
    </form>
  );
}

export function ReportCard({ report, actions }: { report: Report; actions: ReportActions }) {
  const t = useTranslations("staff");
  const tReason = useTranslations("report");
  const format = useFormatter();
  const { target } = report;
  const href = contentHref(target);
  const active = report.status === "open" || report.status === "in_review";
  const headingId = useId();
  const others = report.open_reports_on_target - 1;
  const when = (iso: string) =>
    format.dateTime(new Date(iso), {
      dateStyle: "medium",
      timeStyle: "short",
      // The team works in Israel; the server runs in UTC.
      timeZone: "Asia/Jerusalem",
    });

  return (
    <article
      aria-labelledby={headingId}
      className="flex flex-col gap-4 rounded-card border border-line bg-surface p-5"
    >
      <header className="flex flex-col gap-2">
        <div className="flex flex-wrap items-center gap-2 text-sm">
          {report.urgent ? (
            <span className="rounded-full bg-danger px-3 py-1 font-medium text-bg">
              {t("report.urgent")}
            </span>
          ) : null}
          <span className="rounded-full bg-danger/10 px-3 py-1 font-medium text-danger">
            {tReason(report.reason)}
          </span>
          <span className="rounded-full bg-surface-2 px-3 py-1 text-ink-soft">
            {t(`target.${target.type}`)}
          </span>
          {target.moderation_state === "hidden" ? (
            <span className="rounded-full bg-surface-2 px-3 py-1 font-medium text-ink">
              {t("report.hidden")}
            </span>
          ) : null}
          {!target.available ? (
            <span className="rounded-full bg-surface-2 px-3 py-1 text-ink-muted">
              {t("report.gone")}
            </span>
          ) : null}
        </div>
        <h2 id={headingId} className="text-lg font-medium" dir="auto">
          {href ? (
            <Link href={href} className="hover:text-accent">
              {target.title ?? t(`target.${target.type}`)}
            </Link>
          ) : (
            (target.title ?? t(`target.${target.type}`))
          )}
        </h2>
        {target.author && target.type !== "user" ? (
          <p className="text-sm text-ink-muted">
            {t("report.by", { name: target.author.display_name })}
          </p>
        ) : null}
      </header>

      {target.excerpt ? (
        <blockquote
          dir="auto"
          className="border-s-4 border-line ps-4 whitespace-pre-line text-ink-soft"
        >
          {target.excerpt}
        </blockquote>
      ) : null}

      <dl className="grid gap-x-4 gap-y-1 text-sm sm:grid-cols-[auto_1fr]">
        <dt className="text-ink-muted">{t("report.reportedBy")}</dt>
        <dd>
          {report.reporter?.display_name ?? t("report.deletedReporter")} ·{" "}
          <time dateTime={report.created_at}>{when(report.created_at)}</time>
        </dd>
        {report.details ? (
          <>
            <dt className="text-ink-muted">{t("report.details")}</dt>
            <dd dir="auto" className="whitespace-pre-line">
              {report.details}
            </dd>
          </>
        ) : null}
        {active && others > 0 ? (
          <>
            <dt className="text-ink-muted">{t("report.more")}</dt>
            <dd>{t("report.others", { count: others })}</dd>
          </>
        ) : null}
        {report.assignee ? (
          <>
            <dt className="text-ink-muted">{t("report.assignee")}</dt>
            <dd>{report.assignee.display_name}</dd>
          </>
        ) : null}
        {report.resolution_note ? (
          <>
            <dt className="text-ink-muted">{t("report.decision")}</dt>
            <dd dir="auto" className="whitespace-pre-line">
              {report.resolution_note}
              {report.resolved_at ? (
                <>
                  {" · "}
                  <time dateTime={report.resolved_at}>{when(report.resolved_at)}</time>
                </>
              ) : null}
            </dd>
          </>
        ) : null}
      </dl>

      {active ? (
        <>
          {report.status === "open" ? <ClaimForm claim={actions.claim} /> : null}
          <DecisionForm report={report} decide={actions.decide} />
        </>
      ) : null}
      {!active && target.available && target.moderation_state === "hidden" ? (
        <RestoreForm restore={actions.restore} />
      ) : null}
    </article>
  );
}
