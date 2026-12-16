"use client";

import type { Schemas } from "@crispai/api-client";
import Link from "next/link";
import { useTranslations } from "next-intl";
import { useActionState, useId } from "react";
import { useFormStatus } from "react-dom";
import { toast } from "sonner";

import { ActionToast } from "@/components/form";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import { Textarea } from "@/components/ui/textarea";
import { type FormState, IDLE } from "@/features/auth/form-state";
import { cn } from "@/lib/utils";

import { VerifiedBadge } from "./verified-badge";

type Mine = Schemas["MyVerification"];
type FormAction = (previous: FormState, form: FormData) => Promise<FormState>;

export interface VerificationActions {
  request: FormAction;
  withdraw: (previous: FormState) => Promise<FormState>;
}

const card = "flex flex-col gap-4 rounded-card border border-line bg-surface p-6";

function useOutcome(state: FormState) {
  const t = useTranslations("verification");
  return {
    error: state.error ? t(`errors.${state.error}`) : null,
    success: state.status === "done" && state.values?.done ? t(`done.${state.values.done}`) : null,
  };
}

function PendingButton(props: Parameters<typeof Button>[0]) {
  const { pending } = useFormStatus();
  return <Button {...props} disabled={pending} aria-disabled={pending} />;
}

function Checks({ checks }: { checks: Mine["checks"] }) {
  const t = useTranslations("verification");
  return (
    <ul className="flex flex-col gap-2">
      {checks.map((item) => (
        <li key={item.check} className="flex items-start justify-between gap-3">
          <span>
            {t(`checks.${item.check}`, {
              required: item.required ?? 0,
              current: item.current ?? 0,
            })}
          </span>
          <span
            className={cn(
              "shrink-0 rounded-full px-2.5 py-0.5 text-sm font-medium",
              item.met ? "bg-fresh-soft text-ink" : "bg-surface-2 text-ink-muted",
            )}
          >
            {item.met ? t("met") : t("notMet")}
          </span>
        </li>
      ))}
    </ul>
  );
}

function CopyCode({ code }: { code: string }) {
  const t = useTranslations("verification");
  async function copy() {
    try {
      await navigator.clipboard.writeText(code);
      toast.success(t("copied"));
    } catch {
      toast.error(t("copyFailed"));
    }
  }
  return (
    <div className="flex flex-wrap items-center gap-3">
      <code
        dir="ltr"
        className="rounded-tile bg-surface-2 px-3 py-2 font-mono text-lg tracking-wide select-all"
      >
        {code}
      </code>
      <Button type="button" variant="outline" onClick={copy}>
        {t("copy")}
      </Button>
    </div>
  );
}

function Pending({
  request,
  withdraw,
}: {
  request: NonNullable<Mine["request"]>;
  withdraw: VerificationActions["withdraw"];
}) {
  const t = useTranslations("verification");
  const [state, action] = useActionState(withdraw, IDLE);
  return (
    <section aria-labelledby="verification-pending" className={card}>
      <ActionToast state={state} {...useOutcome(state)} />
      <h2 id="verification-pending" className="text-lg font-medium">
        {t("pendingTitle")}
      </h2>
      <p className="text-ink-muted">{t("pendingBody")}</p>
      <div className="flex flex-col gap-1.5">
        <p className="text-sm text-ink-muted">{t("proofCode")}</p>
        <CopyCode code={request.proof_code} />
      </div>
      <div className="flex flex-col gap-1">
        <p className="text-sm text-ink-muted">{t("linkedAccounts")}</p>
        <ul className="flex flex-col gap-1">
          {request.links.map((link) => (
            <li key={link}>
              <bdi dir="ltr" className="break-all">
                {link}
              </bdi>
            </li>
          ))}
        </ul>
      </div>
      <form action={action}>
        <PendingButton type="submit" variant="outline">
          {t("withdraw")}
        </PendingButton>
      </form>
    </section>
  );
}

function RequestForm({ request }: { request: FormAction }) {
  const t = useTranslations("verification");
  const id = useId();
  const [state, action] = useActionState(request, IDLE);
  const values = state.status === "error" ? (state.values ?? {}) : {};
  const fields = state.fields ?? {};
  return (
    <form action={action} className="flex flex-col gap-5" noValidate>
      <ActionToast state={state} {...useOutcome(state)} />
      <div role="group" aria-labelledby={`${id}-kind`} className="flex flex-col gap-1">
        <p id={`${id}-kind`} className="font-medium">
          {t("kind")}
        </p>
        <RadioGroup
          name="kind"
          defaultValue={values.kind || "creator"}
          aria-labelledby={`${id}-kind`}
        >
          {(["creator", "chef"] as const).map((kind) => (
            <Label
              key={kind}
              className="min-h-11 cursor-pointer items-start gap-3 py-2 font-normal"
            >
              <RadioGroupItem
                value={kind}
                className="mt-0.5"
                aria-describedby={`${id}-${kind}-hint`}
              />
              <span className="flex flex-col gap-0.5">
                <span className="font-medium">
                  {t(kind === "chef" ? "kindChef" : "kindCreator")}
                </span>
                <span id={`${id}-${kind}-hint`} className="text-sm text-ink-muted">
                  {t(kind === "chef" ? "kindChefHint" : "kindCreatorHint")}
                </span>
              </span>
            </Label>
          ))}
        </RadioGroup>
      </div>
      <div className="flex flex-col gap-1.5">
        <Label htmlFor={`${id}-links`}>{t("links")}</Label>
        <Textarea
          id={`${id}-links`}
          name="links"
          dir="ltr"
          rows={3}
          required
          autoComplete="url"
          defaultValue={values.links ?? ""}
          placeholder="https://www.instagram.com/…"
          className="text-base"
          aria-invalid={fields.links ? true : undefined}
          aria-describedby={`${id}-links-${fields.links ? "error" : "hint"}`}
        />
        {fields.links ? (
          <p id={`${id}-links-error`} className="text-sm font-medium text-danger">
            {t(`errors.${fields.links}`)}
          </p>
        ) : (
          <p id={`${id}-links-hint`} className="text-sm text-ink-muted">
            {t("linksHint")}
          </p>
        )}
      </div>
      <div className="flex flex-col gap-1.5">
        <Label htmlFor={`${id}-statement`}>{t("statement")}</Label>
        <Textarea
          id={`${id}-statement`}
          name="statement"
          dir="auto"
          rows={3}
          maxLength={1000}
          defaultValue={values.statement ?? ""}
          className="text-base"
          aria-describedby={`${id}-statement-hint`}
        />
        <p id={`${id}-statement-hint`} className="text-sm text-ink-muted">
          {t("statementHint")}
        </p>
      </div>
      <div>
        <PendingButton type="submit">{t("submit")}</PendingButton>
      </div>
    </form>
  );
}

/** The verified badge page: the badge you have, the request waiting, or the checks and form. */
export function VerificationPanel({ mine, actions }: { mine: Mine; actions: VerificationActions }) {
  const t = useTranslations("verification");
  const request = mine.request;

  if (mine.kind) {
    return (
      <section aria-labelledby="verification-have" className={card}>
        <h2 id="verification-have" className="flex items-center gap-2 text-lg font-medium">
          <VerifiedBadge kind={mine.kind} />
          {t("haveTitle")}
        </h2>
        <p className="text-ink-muted">{t("haveBody", { kind: t(mine.kind) })}</p>
      </section>
    );
  }

  if (request?.status === "pending")
    return <Pending request={request} withdraw={actions.withdraw} />;

  const decided =
    request && (request.status === "rejected" || request.status === "revoked") ? request : null;
  return (
    <>
      {decided && (
        <section aria-labelledby="verification-decided" className={card} role="status">
          <h2 id="verification-decided" className="text-lg font-medium">
            {t(decided.status === "rejected" ? "rejectedTitle" : "revokedTitle")}
          </h2>
          {decided.review_note && <p dir="auto">{t("staffNote", { note: decided.review_note })}</p>}
          <p className="text-ink-muted">{t("askAgain")}</p>
        </section>
      )}
      <section aria-labelledby="verification-checks" className={card}>
        <h2 id="verification-checks" className="text-lg font-medium">
          {t("checksTitle")}
        </h2>
        <Checks checks={mine.checks} />
        {!mine.eligible && (
          <p className="text-ink-muted">
            {t("notEligible")}{" "}
            {mine.checks.some((c) => c.check === "profile_complete" && !c.met) && (
              <Link href="/settings/profile" className="font-medium text-accent hover:text-ink">
                {t("fixProfile")}
              </Link>
            )}
          </p>
        )}
      </section>
      {mine.eligible && (
        <section aria-label={t("submit")} className={card}>
          <RequestForm request={actions.request} />
        </section>
      )}
    </>
  );
}
