import type { Schemas } from "@crispai/api-client";
import { useTranslations } from "next-intl";

import { VideoIcon } from "@/components/icons";
import { imageSrc } from "@/lib/media";
import { cn } from "@/lib/utils";

type MediaRef = Schemas["MediaRef"];

/** "0:24", "1:00": a clip's length the way video players show it. */
export function clipLength(ms: number): string {
  const seconds = Math.max(1, Math.round(ms / 1000));
  return `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, "0")}`;
}

/**
 * The photo or short video that explains one step. A video shows its poster frame and plays only
 * when tapped, with the browser's own controls (sound included, never on its own). Nothing
 * downloads until then.
 */
export function StepMedia({
  media,
  stepName,
  className,
}: {
  media: MediaRef;
  /** The step's name ("שלב 3"), for the accessible label. */
  stepName: string;
  className?: string;
}) {
  const t = useTranslations("recipe");
  const box = "w-full rounded-card bg-surface-2 object-contain";
  const ratio =
    media.width && media.height ? { aspectRatio: `${media.width} / ${media.height}` } : undefined;

  if (media.kind === "video" && media.video_url) {
    return (
      <figure data-step-media className={cn("flex flex-col gap-1.5 print:hidden", className)}>
        <video
          controls
          playsInline
          preload="none"
          poster={imageSrc(media, "lg")}
          src={media.video_url}
          aria-label={t("stepVideo", { name: stepName })}
          className={cn(box, "max-h-[60vh] bg-black")}
          style={ratio}
        />
        {media.duration_ms ? (
          <figcaption className="inline-flex items-center gap-1.5 text-sm text-ink-muted">
            <VideoIcon size={16} />
            {t("videoLength", { time: clipLength(media.duration_ms) })}
          </figcaption>
        ) : null}
      </figure>
    );
  }

  const src = imageSrc(media, "md");
  if (!src) return null;
  return (
    <figure data-step-media className={className}>
      {/* eslint-disable-next-line @next/next/no-img-element -- sizes come from the API */}
      <img
        src={src}
        srcSet={
          media.urls?.md && media.urls?.lg
            ? `${media.urls.md} 800w, ${media.urls.lg} 1600w`
            : undefined
        }
        sizes="(min-width: 1024px) 640px, 100vw"
        alt={media.alt || t("stepPhoto", { name: stepName })}
        loading="lazy"
        decoding="async"
        className={cn(box, "max-h-[60vh]")}
        style={ratio}
      />
    </figure>
  );
}
