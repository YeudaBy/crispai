"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { useTranslations } from "next-intl";
import { toast } from "sonner";

import {
  CheckIcon,
  DotsIcon,
  EditIcon,
  FlagIcon,
  ShareIcon,
  UserPlusIcon,
} from "@/components/icons";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { browserApi } from "@/lib/api/browser";
import { haptic } from "@/lib/haptics";

import { ReportDialog } from "./report-dialog";
import { useSignIn } from "./use-sign-in";

type Relationship = Schemas["Relationship"];

const wide =
  "inline-flex min-h-11 flex-1 items-center justify-center gap-2 rounded-full px-5 font-medium transition-[color,background-color,border-color,transform] duration-(--duration-fast) ease-out active:scale-[0.97] disabled:opacity-60 sm:flex-none data-pop:animate-pop";
const filled = `${wide} bg-primary text-primary-foreground hover:bg-primary/90`;
const outlined = `${wide} border border-line-strong bg-surface hover:border-primary`;
const round =
  "inline-flex size-11 shrink-0 items-center justify-center rounded-full border border-line-strong bg-surface transition-[border-color,transform] duration-(--duration-fast) hover:border-primary active:scale-95";

/**
 * The buttons under a profile header, like on a social profile: Follow (or Edit profile on your
 * own), Share, and a menu with Block and Report. See docs/design.md#profile.
 */
export function ProfileActions({
  userId,
  name,
  isMe,
  initial,
  signedIn,
}: {
  userId: string;
  name: string;
  isMe: boolean;
  initial: Relationship | null;
  signedIn: boolean;
}) {
  const t = useTranslations("social");
  const router = useRouter();
  const signIn = useSignIn();
  const [rel, setRel] = useState(initial);
  const [busy, setBusy] = useState(false);
  const [popped, setPopped] = useState(false);
  const [confirmBlock, setConfirmBlock] = useState(false);
  const [reporting, setReporting] = useState(false);
  const path = { params: { path: { user_id: userId } } };

  async function run(action: () => Promise<Relationship>) {
    if (!signedIn) return signIn();
    setBusy(true);
    try {
      const next = await action();
      setRel(next);
      if (next.following && !rel?.following) {
        haptic("tick");
        setPopped(true);
        setTimeout(() => setPopped(false), 400);
      }
      router.refresh();
    } catch {
      haptic("error");
      toast.error(t("actionFailed"));
    } finally {
      setBusy(false);
    }
  }

  async function share() {
    const url = window.location.href.split("?")[0] ?? window.location.href;
    if (navigator.share) {
      await navigator.share({ title: name, url }).catch(() => undefined);
      return;
    }
    await navigator.clipboard?.writeText(url).catch(() => undefined);
    toast.success(t("copied"));
  }

  const following = rel?.following ?? false;
  const blocked = rel?.blocked ?? false;
  const toggleFollow = () =>
    run(async () =>
      unwrap(
        following
          ? await browserApi.DELETE("/v1/users/{user_id}/follow", path)
          : await browserApi.POST("/v1/users/{user_id}/follow", path),
      ),
    );
  const toggleBlock = () =>
    run(async () =>
      unwrap(
        blocked
          ? await browserApi.DELETE("/v1/users/{user_id}/block", path)
          : await browserApi.POST("/v1/users/{user_id}/block", path),
      ),
    );

  return (
    <div className="flex items-center gap-2">
      {isMe ? (
        <Link href="/settings/profile" className={outlined}>
          <EditIcon /> {t("editProfile")}
        </Link>
      ) : blocked ? (
        <button type="button" disabled={busy} onClick={toggleBlock} className={outlined}>
          {t("unblock")}
        </button>
      ) : (
        <button
          type="button"
          disabled={busy}
          aria-pressed={following}
          onClick={toggleFollow}
          data-pop={popped || undefined}
          className={following ? outlined : filled}
        >
          {following ? <CheckIcon /> : <UserPlusIcon />}
          {following ? t("following") : t("follow")}
        </button>
      )}
      <button
        type="button"
        onClick={share}
        className={isMe ? outlined : round}
        aria-label={t("shareProfile")}
      >
        <ShareIcon />
        {isMe && t("shareProfile")}
      </button>
      {!isMe && signedIn && (
        <DropdownMenu>
          <DropdownMenuTrigger className={round} aria-label={t("moreActions")}>
            <DotsIcon />
          </DropdownMenuTrigger>
          <DropdownMenuContent align="end">
            {!blocked && (
              <>
                <DropdownMenuItem onSelect={() => setConfirmBlock(true)}>
                  {t("block")}
                </DropdownMenuItem>
                <DropdownMenuSeparator />
              </>
            )}
            <DropdownMenuItem variant="destructive" onSelect={() => setReporting(true)}>
              <FlagIcon /> {t("report")}
            </DropdownMenuItem>
          </DropdownMenuContent>
        </DropdownMenu>
      )}
      <AlertDialog open={confirmBlock} onOpenChange={setConfirmBlock}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>{t("blockTitle", { name })}</AlertDialogTitle>
            <AlertDialogDescription>{t("blockConfirm")}</AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>{t("cancel")}</AlertDialogCancel>
            <AlertDialogAction onClick={toggleBlock}>{t("block")}</AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
      {reporting && (
        <ReportDialog targetType="user" targetId={userId} onClose={() => setReporting(false)} />
      )}
    </div>
  );
}
