"use client";

import { useTranslations } from "next-intl";
import { useEffect, useState } from "react";
import { toast } from "sonner";

import { Button } from "@/components/ui/button";

import { currentPushState, disablePush, enablePush, type PushState } from "./web-push";

/** Turns pushes on or off for this browser. Settings per type live in the form around it. */
export function PushSwitch() {
  const t = useTranslations("settings.push");
  const [state, setState] = useState<PushState | null>(null);
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    let live = true;
    currentPushState()
      .catch((): PushState => "unavailable")
      .then((next) => {
        if (live) setState(next);
      });
    return () => {
      live = false;
    };
  }, []);

  async function toggle() {
    setBusy(true);
    try {
      setState(await (state === "on" ? disablePush() : enablePush()));
    } catch {
      toast.error(t("failed"));
    } finally {
      setBusy(false);
    }
  }

  const canToggle = state === "on" || state === "off";
  return (
    <div
      className="flex flex-col gap-2 rounded-card border border-border bg-card p-4"
      aria-live="polite"
    >
      <p className="font-medium">{t("title")}</p>
      {state && <p className="text-sm text-muted-foreground">{t(state)}</p>}
      {canToggle && (
        <Button
          type="button"
          variant={state === "on" ? "outline" : "default"}
          className="self-start"
          onClick={toggle}
          disabled={busy}
        >
          {state === "on" ? t("disable") : t("enable")}
        </Button>
      )}
    </div>
  );
}
