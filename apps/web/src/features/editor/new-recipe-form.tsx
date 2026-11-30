"use client";

import { useActionState } from "react";
import { useTranslations } from "next-intl";

import { IDLE } from "@/features/auth/form-state";

import { createDraft } from "./actions";

export function NewRecipeForm() {
  const t = useTranslations("editor");
  const ta = useTranslations("auth.errors");
  const [state, action, pending] = useActionState(createDraft, IDLE);
  return (
    <form action={action} className="flex max-w-xl flex-col gap-4">
      <label className="flex flex-col gap-1 font-semibold">
        {t("titleLabel")}
        <input
          name="title"
          required
          maxLength={120}
          dir="auto"
          autoFocus
          defaultValue={typeof state.values?.title === "string" ? state.values.title : ""}
          placeholder={t("titlePlaceholder")}
          className="min-h-12 rounded-xl border border-line bg-surface px-4 text-xl"
        />
      </label>
      <label className="flex flex-col gap-1 font-semibold">
        {t("language")}
        <select
          name="language"
          defaultValue="he"
          className="min-h-11 rounded-xl border border-line bg-surface px-3"
        >
          <option value="he">{t("languageHe")}</option>
          <option value="en">{t("languageEn")}</option>
        </select>
      </label>
      {state.status === "error" && (
        <p role="alert" className="text-danger">
          {ta(state.error ?? "generic")}
        </p>
      )}
      <button
        type="submit"
        disabled={pending}
        className="min-h-12 self-start rounded-full bg-accent px-8 text-lg font-semibold text-accent-ink disabled:opacity-60"
      >
        {pending ? t("creating") : t("create")}
      </button>
    </form>
  );
}
