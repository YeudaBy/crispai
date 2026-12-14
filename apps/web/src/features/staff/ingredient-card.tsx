"use client";

import type { Schemas } from "@crispai/api-client";
import Link from "next/link";
import { useFormatter, useTranslations } from "next-intl";
import { useActionState, useId } from "react";
import { useFormStatus } from "react-dom";

import { ActionToast } from "@/components/form";
import { IngredientPicture } from "@/components/ingredient-picture";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { NativeSelect } from "@/components/ui/native-select";
import { type FormState, IDLE } from "@/features/auth/form-state";

type Suggestion = Schemas["AdminIngredientSuggestion"];
type Category = Schemas["IngredientCategoryOut"];
type FormAction = (previous: FormState, form: FormData) => Promise<FormState>;

export interface IngredientReviewActions {
  approve: FormAction;
  reject: FormAction;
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

function FieldError({ id, code }: { id: string; code: string | undefined }) {
  const t = useTranslations("staff");
  if (!code) return null;
  return (
    <p id={id} className="text-sm font-medium text-danger">
      {t(`errors.${code}`)}
    </p>
  );
}

function ApproveForm({
  suggestion,
  categories,
  approve,
}: {
  suggestion: Suggestion;
  categories: Category[];
  approve: FormAction;
}) {
  const t = useTranslations("staff.ingredients");
  const id = useId();
  const [state, action] = useActionState(approve, IDLE);
  const fields = state.fields ?? {};
  return (
    <form action={action} className="flex flex-col gap-3" noValidate>
      <ActionToast state={state} {...useOutcome(state)} />
      <div className="grid gap-3 sm:grid-cols-2">
        <div className="flex flex-col gap-1.5">
          <Label htmlFor={`${id}-he`}>{t("nameHe")}</Label>
          <Input
            id={`${id}-he`}
            name="name_he"
            dir="rtl"
            maxLength={80}
            defaultValue={suggestion.names.he ?? ""}
            className="text-base"
            aria-invalid={fields.name_he ? true : undefined}
            aria-describedby={fields.name_he ? `${id}-he-error` : undefined}
          />
          <FieldError id={`${id}-he-error`} code={fields.name_he} />
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor={`${id}-en`}>{t("nameEn")}</Label>
          <Input
            id={`${id}-en`}
            name="name_en"
            dir="ltr"
            lang="en"
            maxLength={80}
            defaultValue={suggestion.names.en ?? ""}
            className="text-base"
            aria-invalid={fields.name_en ? true : undefined}
            aria-describedby={`${id}-en-${fields.name_en ? "error" : "hint"}`}
          />
          {fields.name_en ? (
            <FieldError id={`${id}-en-error`} code={fields.name_en} />
          ) : (
            <p id={`${id}-en-hint`} className="text-sm text-ink-muted">
              {t("nameEnHint")}
            </p>
          )}
        </div>
      </div>
      <div className="flex flex-col gap-1.5">
        <Label htmlFor={`${id}-category`}>{t("category")}</Label>
        <NativeSelect
          id={`${id}-category`}
          name="category"
          defaultValue={suggestion.category ?? ""}
          aria-invalid={fields.category ? true : undefined}
          aria-describedby={fields.category ? `${id}-category-error` : undefined}
        >
          <option value="">{t("noCategory")}</option>
          {categories.map((category) => (
            <option key={category.code} value={category.code}>
              {category.name}
            </option>
          ))}
        </NativeSelect>
        <FieldError id={`${id}-category-error`} code={fields.category} />
      </div>
      <div>
        <PendingButton type="submit">{t("approve")}</PendingButton>
      </div>
    </form>
  );
}

function RejectForm({ suggestion, reject }: { suggestion: Suggestion; reject: FormAction }) {
  const t = useTranslations("staff.ingredients");
  const id = useId();
  const [state, action] = useActionState(reject, IDLE);
  return (
    <form action={action} className="flex flex-col gap-3 border-t border-line pt-4" noValidate>
      <ActionToast state={state} {...useOutcome(state)} />
      <fieldset className="flex flex-col gap-1">
        <legend className="mb-1 font-medium">{t("mergeInto")}</legend>
        {suggestion.similar.map((item) => (
          <label
            key={item.id}
            className="flex min-h-11 cursor-pointer items-center gap-3 rounded-lg px-2 hover:bg-surface-2"
          >
            <input type="radio" name="merge_into_id" value={item.id} className="size-5" />
            <IngredientPicture src={item.image_url} className="size-8" />
            <span>{item.name}</span>
          </label>
        ))}
        <label
          htmlFor={`${id}-none`}
          className="flex min-h-11 cursor-pointer items-center gap-3 rounded-lg px-2 hover:bg-surface-2"
        >
          <input
            id={`${id}-none`}
            type="radio"
            name="merge_into_id"
            value=""
            defaultChecked
            className="size-5"
          />
          <span>{t("mergeNone")}</span>
        </label>
      </fieldset>
      <div>
        <PendingButton type="submit" variant="outline">
          {t("reject")}
        </PendingButton>
      </div>
    </form>
  );
}

/** One ingredient an author added: who added it, where it's used, and the two decisions. */
export function IngredientReviewCard({
  suggestion,
  categories,
  actions,
}: {
  suggestion: Suggestion;
  categories: Category[];
  actions: IngredientReviewActions;
}) {
  const t = useTranslations("staff.ingredients");
  const format = useFormatter();
  const name = suggestion.names.he ?? Object.values(suggestion.names)[0] ?? suggestion.slug;
  const author = suggestion.created_by;
  return (
    <article className="flex flex-col gap-4 rounded-card border border-line bg-surface p-6">
      <header className="flex flex-col gap-1">
        <h2 className="text-lg font-medium" dir="auto">
          {name}
        </h2>
        <p className="text-sm text-ink-muted">
          {author ? (
            <Link href={`/@${author.handle}`} className="hover:text-ink">
              {t("addedBy", {
                name: author.display_name,
                date: format.dateTime(new Date(suggestion.created_at), { dateStyle: "medium" }),
              })}
            </Link>
          ) : (
            format.dateTime(new Date(suggestion.created_at), { dateStyle: "medium" })
          )}
          {" · "}
          {t("lines", { count: suggestion.lines })}
        </p>
      </header>
      <ApproveForm suggestion={suggestion} categories={categories} approve={actions.approve} />
      <RejectForm suggestion={suggestion} reject={actions.reject} />
    </article>
  );
}
