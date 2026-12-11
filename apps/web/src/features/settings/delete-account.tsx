"use client";

import { useTranslations } from "next-intl";
import { useActionState } from "react";
import { useFormStatus } from "react-dom";

import { FormAlert } from "@/components/form";
import {
  AlertDialog,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
  AlertDialogTrigger,
} from "@/components/ui/alert-dialog";
import { Button } from "@/components/ui/button";
import { IDLE } from "@/features/auth/form-state";

import { deleteAccount } from "./actions";

function ConfirmButton() {
  const { pending } = useFormStatus();
  const t = useTranslations("settings");
  // A plain submit, not AlertDialogAction: the dialog stays open while the request runs and
  // when it fails, so the error shows where the person is looking.
  return (
    <Button type="submit" variant="destructive" disabled={pending} aria-disabled={pending}>
      {pending ? t("deletingAccount") : t("deleteAccountConfirm")}
    </Button>
  );
}

/** Deleting the account takes two presses: one opens the explanation, the second deletes. */
export function DeleteAccount() {
  const t = useTranslations("settings");
  const [state, action] = useActionState(deleteAccount, IDLE);
  return (
    <AlertDialog>
      <AlertDialogTrigger asChild>
        <Button variant="outline" className="self-start border-danger text-danger">
          {t("deleteAccount")}
        </Button>
      </AlertDialogTrigger>
      <AlertDialogContent>
        <form action={action} className="flex flex-col gap-4">
          <AlertDialogHeader>
            <AlertDialogTitle>{t("deleteAccountTitle")}</AlertDialogTitle>
            <AlertDialogDescription>{t("deleteAccountBody")}</AlertDialogDescription>
          </AlertDialogHeader>
          {state.error ? <FormAlert tone="error">{t("deleteAccountFailed")}</FormAlert> : null}
          <AlertDialogFooter>
            <AlertDialogCancel type="button">{t("cancel")}</AlertDialogCancel>
            <ConfirmButton />
          </AlertDialogFooter>
        </form>
      </AlertDialogContent>
    </AlertDialog>
  );
}
