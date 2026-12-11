"use client";

import { useActionState } from "react";
import { useTranslations } from "next-intl";

import { ActionToast } from "@/components/form";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { IDLE } from "@/features/auth/form-state";

import { createDraft } from "./actions";

export function NewRecipeForm() {
  const t = useTranslations("editor");
  const ta = useTranslations("auth.errors");
  const [state, action, pending] = useActionState(createDraft, IDLE);
  return (
    <form action={action} className="flex max-w-xl flex-col gap-4">
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="new-recipe-title">{t("titleLabel")}</Label>
        <Input
          id="new-recipe-title"
          name="title"
          required
          maxLength={120}
          dir="auto"
          autoFocus
          defaultValue={typeof state.values?.title === "string" ? state.values.title : ""}
          placeholder={t("titlePlaceholder")}
          className="min-h-12 text-xl"
        />
      </div>
      <div className="flex flex-col gap-1.5">
        <Label id="new-recipe-language">{t("language")}</Label>
        <Select name="language" defaultValue="he">
          <SelectTrigger aria-labelledby="new-recipe-language" className="sm:w-60">
            <SelectValue />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value="he">{t("languageHe")}</SelectItem>
            <SelectItem value="en">{t("languageEn")}</SelectItem>
          </SelectContent>
        </Select>
      </div>
      <ActionToast
        state={state}
        error={state.status === "error" ? ta(state.error ?? "generic") : null}
      />
      <Button type="submit" disabled={pending} className="self-start px-8">
        {pending ? t("creating") : t("create")}
      </Button>
    </form>
  );
}
