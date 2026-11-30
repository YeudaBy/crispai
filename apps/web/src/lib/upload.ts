"use client";

import { unwrap } from "@crispai/api-client";

import { browserApi } from "@/lib/api/browser";

export const ACCEPTED_IMAGES = "image/jpeg,image/png,image/webp";
const MAX_BYTES = 15 * 1024 * 1024;
type Allowed = "image/jpeg" | "image/png" | "image/webp";

export class UploadError extends Error {}

/**
 * Upload an image and wait until the worker has processed it (resized, metadata stripped).
 * Returns the media id and its large URL.
 */
export async function uploadImage(
  file: File,
  onPhase?: (phase: "uploading" | "processing") => void,
): Promise<{ id: string; url: string | null }> {
  if (!ACCEPTED_IMAGES.split(",").includes(file.type) || file.size > MAX_BYTES) {
    throw new UploadError("unsupported");
  }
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
  for (let attempt = 0; attempt < 40 && media.status !== "ready"; attempt++) {
    if (media.status === "failed" || media.status === "rejected") {
      throw new UploadError("processing failed");
    }
    await new Promise((resolve) => setTimeout(resolve, 750));
    media = unwrap(
      await browserApi.GET("/v1/media/{media_id}", {
        params: { path: { media_id: ticket.media_id } },
      }),
    );
  }
  if (media.status !== "ready") throw new UploadError("processing timed out");
  return { id: media.id, url: media.urls.lg ?? media.urls.md ?? null };
}
