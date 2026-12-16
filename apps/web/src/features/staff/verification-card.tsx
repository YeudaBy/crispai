"use client";

import type { Schemas } from "@crispai/api-client";
import Link from "next/link";
import { useFormatter, useTranslations } from "next-intl";
import { useActionState, useId } from "react";
import { useFormStatus } from "react-dom";

import { ActionToast } from "@/components/form";
import { UserAvatar } from "@/components/user-avatar";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { NativeSelect } from "@/components/ui/native-select";
import { Textarea } from "@/components/ui/textarea";
import { type FormState, IDLE } from "@/features/auth/form-state";
import { VerifiedBadge } from "@/features/verification/verified-badge";

type Verification = Schemas["AdminVerification"];
type FormAction = (previous: FormState, form: FormData) => Promise<FormState>;

export interface VerificationReviewActions {
  approve: FormAction;
  reject: FormAction;
  revoke: FormAction;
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

function NoteField({
  id,
  label,
  required,
  error,
}: {
  id: string;
  label: string;
  required: boolean;
  error: string | undefined;
}) {
  const t = useTranslations("staff");
  return (
    <div className="flex flex-col gap-1.5">
      <Label htmlFor={id}>{label}</Label>
      <Textarea
        id={id}
        name="note"
        dir="auto"
        rows={2}
        maxLength={1000}
        required={required}
        className="text-base"
        aria-invalid={error ? true : undefined}
        aria-describedby={error ? `${id}-error` : undefined}
      />
      {error && (
        <p id={`${id}-error`} className="text-sm font-medium text-danger">
          {t(`errors.${error}`)}
        </p>
      )}
    </div>
  );
}

function ApproveForm({ item, approve }: { item: Verification; approve: FormAction }) {
  const t = useTranslations("staff.verifications");
  const tv = useTranslations("verification");
  const id = useId();
  const [state, action] = useActionState(approve, IDLE);
  return (
    <form action={action} className="flex flex-col gap-3" noValidate>
      <ActionToast state={state} {...useOutcome(state)} />
      <div className="flex flex-col gap-1.5">
        <Label htmlFor={`${id}-kind`}>{t("grantAs")}</Label>
        <NativeSelect id={`${id}-kind`} name="kind" defaultValue={item.kind}>
          <option value="creator">{tv("creator")}</option>
          <option value="chef">{tv("chef")}</option>
        </NativeSelect>
      </div>
      <NoteField
        id={`${id}-note`}
        label={t("noteOptional")}
        required={false}
        error={state.fields?.note}
      />
      <div>
        <PendingButton type="submit">{t("approve")}</PendingButton>
      </div>
    </form>
  );
}

function NoteForm({
  action: run,
  label,
  variant,
}: {
  action: FormAction;
  label: string;
  variant: "outline" | "destructive";
}) {
  const t = useTranslations("staff.verifications");
  const id = useId();
  const [state, action] = useActionState(run, IDLE);
  return (
    <form action={action} className="flex flex-col gap-3 border-t border-line pt-4" noValidate>
      <ActionToast state={state} {...useOutcome(state)} />
      <NoteField id={`${id}-note`} label={t("noteRequired")} required error={state.fields?.note} />
      <div>
        <PendingButton type="submit" variant={variant}>
          {label}
        </PendingButton>
      </div>
    </form>
  );
}

/** One badge request: who asked, their numbers, the code to look for, and the decisions. */
export function VerificationReviewCard({
  item,
  actions,
}: {
  item: Verification;
  actions: VerificationReviewActions;
}) {
  const t = useTranslations("staff.verifications");
  const tv = useTranslations("verification");
  const format = useFormatter();
  const date = (value: string) => format.dateTime(new Date(value), { dateStyle: "medium" });
  const headingId = useId();
  return (
    <article
      aria-labelledby={headingId}
      className="flex flex-col gap-4 rounded-card border border-line bg-surface p-6"
    >
      <header className="flex items-start gap-3">
        <UserAvatar user={item.user} face="small" className="size-12 shrink-0" />
        <div className="flex min-w-0 flex-col gap-0.5">
          <h2 id={headingId} className="flex items-center gap-1.5 text-lg font-medium">
            <Link href={`/@${item.user.handle}`} className="truncate hover:text-accent">
              {item.user.display_name}
            </Link>
            <VerifiedBadge kind={item.user.verification_kind ?? null} size={18} />
          </h2>
          <p className="text-sm text-ink-muted">
            <bdi dir="ltr">@{item.user.handle}</bdi> ·{" "}
            {t("asked", { kind: tv(item.kind), date: date(item.created_at) })}
          </p>
          <p className="text-sm text-ink-muted">
            {t("stats", {
              recipes: item.recipe_count,
              followers: item.follower_count,
              date: date(item.account_created_at),
            })}{" "}
            · {item.mfa_enabled ? t("mfaOn") : t("mfaOff")}
          </p>
        </div>
      </header>

      <div className="flex flex-col gap-1">
        <p className="text-sm text-ink-muted">{t("proofCode")}</p>
        <code
          dir="ltr"
          className="self-start rounded-tile bg-surface-2 px-3 py-1.5 font-mono select-all"
        >
          {item.proof_code}
        </code>
      </div>

      <div className="flex flex-col gap-1">
        <p className="text-sm text-ink-muted">{t("links")}</p>
        <ul className="flex flex-col gap-1">
          {item.links.map((link) => (
            <li key={link}>
              <a
                href={link}
                target="_blank"
                rel="noopener noreferrer nofollow"
                className="inline-flex min-h-11 items-center break-all text-accent hover:text-ink"
              >
                <bdi dir="ltr">{link}</bdi>
              </a>
            </li>
          ))}
        </ul>
      </div>

      {item.statement && (
        <div className="flex flex-col gap-1">
          <p className="text-sm text-ink-muted">{t("statement")}</p>
          <p dir="auto" className="whitespace-pre-line">
            {item.statement}
          </p>
        </div>
      )}

      {item.status === "pending" ? (
        <>
          <ApproveForm item={item} approve={actions.approve} />
          <NoteForm action={actions.reject} label={t("reject")} variant="outline" />
        </>
      ) : (
        <div className="flex flex-col gap-1 border-t border-line pt-4 text-sm text-ink-muted">
          {item.reviewer && item.decided_at && (
            <p>
              {t("decidedBy", { name: item.reviewer.display_name, date: date(item.decided_at) })}
            </p>
          )}
          {item.review_note && <p dir="auto">{t("staffNote", { note: item.review_note })}</p>}
        </div>
      )}
      {item.status === "approved" && item.user.verification_kind && (
        <NoteForm action={actions.revoke} label={t("revoke")} variant="destructive" />
      )}
    </article>
  );
}
