"use client";

import { useId, useRef, useState } from "react";
import { useTranslations } from "next-intl";

import { PhotoIcon, TrashIcon, VideoIcon } from "@/components/icons";
import { clipLength } from "@/features/recipe/step-media";
import { ACCEPTED_STEP_MEDIA, UploadError, uploadStepMedia } from "@/lib/upload";

import type { StepMediaValue } from "./model";

type Status = { kind: "busy"; text: string } | { kind: "error"; text: string } | null;

/**
 * A photo or a short video for one step, to show a harder step. A pill opens the file picker;
 * once set, a small preview replaces it, with a button to remove it. Tapping the preview picks
 * another file.
 */
export function StepMediaControl({
  name,
  value,
  onChange,
}: {
  /** The step's accessible name ("שלב 2"). */
  name: string;
  value: StepMediaValue | undefined;
  onChange: (media: StepMediaValue | null) => void;
}) {
  const t = useTranslations("editor");
  const tr = useTranslations("recipe");
  const input = useRef<HTMLInputElement>(null);
  const statusId = useId();
  const [status, setStatus] = useState<Status>(null);
  const busy = status?.kind === "busy";

  async function pick(file: File | undefined) {
    if (!file) return;
    try {
      const media = await uploadStepMedia(file, (phase) =>
        setStatus({
          kind: "busy",
          text:
            phase === "processing" && file.type.startsWith("video/")
              ? t("stepMediaProcessing")
              : t("stepMediaUploading"),
        }),
      );
      onChange(media);
      setStatus(null);
    } catch (error) {
      const problem = error instanceof UploadError ? error.problem : "failed";
      setStatus({
        kind: "error",
        text:
          problem === "tooLong"
            ? t("stepVideoTooLong")
            : problem === "tooBig"
              ? t("stepVideoTooBig")
              : t("stepMediaFailed"),
      });
    } finally {
      if (input.current) input.current.value = "";
    }
  }

  const pill =
    "inline-flex min-h-11 items-center gap-1.5 rounded-full border border-dashed border-line px-3 text-sm font-medium text-ink-soft outline-none hover:border-ink-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring disabled:opacity-60";

  return (
    <>
      <input
        ref={input}
        type="file"
        accept={ACCEPTED_STEP_MEDIA}
        className="sr-only"
        tabIndex={-1}
        aria-hidden
        onChange={(e) => void pick(e.target.files?.[0])}
      />
      {value ? (
        <span className="inline-flex items-center gap-1 rounded-full border border-primary bg-accent-soft p-1">
          <button
            type="button"
            disabled={busy}
            onClick={() => input.current?.click()}
            aria-label={t("replaceStepMediaFor", { name })}
            aria-describedby={status ? statusId : undefined}
            className="inline-flex min-h-11 items-center gap-2 rounded-full pe-2 text-sm font-medium outline-none focus-visible:ring-2 focus-visible:ring-ring"
          >
            <span className="relative size-11 shrink-0 overflow-hidden rounded-full bg-surface-2">
              {value.posterUrl && (
                // eslint-disable-next-line @next/next/no-img-element -- already resized by the API
                <img src={value.posterUrl} alt="" className="size-full object-cover" />
              )}
              {value.kind === "video" && (
                <span className="absolute inset-0 flex items-center justify-center bg-black/30 text-white">
                  <VideoIcon size={18} />
                </span>
              )}
            </span>
            {value.kind === "video" && value.durationMs
              ? tr("videoLength", { time: clipLength(value.durationMs) })
              : t("replaceStepMedia")}
          </button>
          <button
            type="button"
            disabled={busy}
            onClick={() => {
              setStatus(null);
              onChange(null);
            }}
            aria-label={t("removeStepMediaFor", { name })}
            className="inline-flex size-11 items-center justify-center rounded-full text-ink-soft outline-none hover:bg-surface hover:text-danger focus-visible:ring-2 focus-visible:ring-ring"
          >
            <TrashIcon size={18} />
          </button>
        </span>
      ) : (
        <button
          type="button"
          disabled={busy}
          onClick={() => input.current?.click()}
          aria-label={t("addStepMediaFor", { name })}
          aria-describedby={status ? statusId : undefined}
          className={pill}
        >
          <PhotoIcon size={16} />
          {t("addStepMedia")}
        </button>
      )}
      <span
        id={statusId}
        role="status"
        className={
          status?.kind === "error" ? "basis-full text-sm text-danger" : "text-sm text-ink-muted"
        }
      >
        {status?.text}
      </span>
    </>
  );
}
