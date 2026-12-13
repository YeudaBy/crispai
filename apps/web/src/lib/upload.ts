"use client";

import { unwrap, type Schemas } from "@crispai/api-client";

import type { StepMediaValue } from "@/features/editor/model";
import { browserApi } from "@/lib/api/browser";

export const ACCEPTED_IMAGES = "image/jpeg,image/png,image/webp";
export const ACCEPTED_VIDEOS = "video/mp4,video/quicktime,video/webm";
/** What a recipe step takes: a photo or a short video. */
export const ACCEPTED_STEP_MEDIA = `${ACCEPTED_IMAGES},${ACCEPTED_VIDEOS}`;
const MAX_IMAGE_BYTES = 15 * 1024 * 1024;
export const MAX_VIDEO_BYTES = 100 * 1024 * 1024;
export const MAX_VIDEO_SECONDS = 60;
type Allowed = Schemas["UploadRequest"]["content_type"];
type MediaOut = Schemas["MediaOut"];

/** Why an upload failed, when the person can do something about it. */
export type UploadProblem = "unsupported" | "tooBig" | "tooLong" | "failed";

export class UploadError extends Error {
  constructor(
    message: string,
    readonly problem: UploadProblem = "failed",
  ) {
    super(message);
  }
}

export type UploadPhase = "uploading" | "processing";

export function isVideoFile(file: File): boolean {
  return ACCEPTED_VIDEOS.split(",").includes(file.type);
}

/**
 * The clip's length, read by the browser before anything is sent. `null` when the browser
 * cannot tell (some MOV/WebM files); the server checks again either way.
 */
export function videoSeconds(file: File): Promise<number | null> {
  return new Promise((resolve) => {
    const video = document.createElement("video");
    const url = URL.createObjectURL(file);
    const done = (seconds: number | null) => {
      URL.revokeObjectURL(url);
      video.removeAttribute("src");
      resolve(seconds);
    };
    video.preload = "metadata";
    video.muted = true;
    video.onloadedmetadata = () => done(Number.isFinite(video.duration) ? video.duration : null);
    video.onerror = () => done(null);
    video.src = url;
  });
}

async function upload(
  file: File,
  kind: "image" | "video",
  onPhase?: (phase: UploadPhase) => void,
): Promise<MediaOut> {
  onPhase?.("uploading");
  const ticket = unwrap(
    await browserApi.POST("/v1/media/uploads", {
      body: { content_type: file.type as Allowed, size: file.size },
    }),
  );
  const put = await fetch(ticket.upload.url, {
    method: "PUT",
    headers: ticket.upload.headers,
    body: file,
  });
  if (!put.ok) throw new UploadError(`upload ${put.status}`);
  onPhase?.("processing");
  let media = unwrap(
    await browserApi.POST("/v1/media/{media_id}/complete", {
      params: { path: { media_id: ticket.media_id } },
    }),
  );
  // Photos are ready in a second or two; a video is re-encoded first, which takes longer.
  const [attempts, delay] = kind === "video" ? [240, 1000] : [40, 750];
  for (let attempt = 0; attempt < attempts && media.status !== "ready"; attempt++) {
    if (media.status === "failed" || media.status === "rejected") {
      throw new UploadError("processing failed");
    }
    await new Promise((resolve) => setTimeout(resolve, delay));
    media = unwrap(
      await browserApi.GET("/v1/media/{media_id}", {
        params: { path: { media_id: ticket.media_id } },
      }),
    );
  }
  if (media.status !== "ready") throw new UploadError("processing timed out");
  return media;
}

/**
 * Upload an image and wait until the worker has processed it (resized, metadata stripped).
 * Returns the media id and its large URL.
 */
export async function uploadImage(
  file: File,
  onPhase?: (phase: UploadPhase) => void,
): Promise<{ id: string; url: string | null }> {
  if (!ACCEPTED_IMAGES.split(",").includes(file.type) || file.size > MAX_IMAGE_BYTES) {
    throw new UploadError("unsupported", "unsupported");
  }
  const media = await upload(file, "image", onPhase);
  return { id: media.id, url: media.urls.lg ?? media.urls.md ?? null };
}

/**
 * Upload a photo or a short video for a recipe step. Videos are checked here first (type, size,
 * at most a minute) so a long clip is refused before it is sent.
 */
export async function uploadStepMedia(
  file: File,
  onPhase?: (phase: UploadPhase) => void,
): Promise<StepMediaValue> {
  if (!isVideoFile(file)) {
    const image = await uploadImage(file, onPhase);
    return { id: image.id, kind: "image", posterUrl: image.url, videoUrl: null, durationMs: null };
  }
  if (file.size > MAX_VIDEO_BYTES) throw new UploadError("too big", "tooBig");
  const seconds = await videoSeconds(file);
  if (seconds !== null && seconds > MAX_VIDEO_SECONDS + 1) {
    throw new UploadError("too long", "tooLong");
  }
  const media = await upload(file, "video", onPhase);
  return {
    id: media.id,
    kind: "video",
    posterUrl: media.urls.md ?? media.urls.lg ?? null,
    videoUrl: media.urls.video ?? null,
    durationMs: media.duration_ms ?? null,
  };
}
