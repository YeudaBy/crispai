/** Image sizes the API makes for every photo: thumb 320px, md 800px, lg 1600px. */
export type ImageSize = "thumb" | "md" | "lg";

type SizedImage = { url?: string | null; urls?: Record<string, string> };

/** The URL of one size of a photo, falling back to the default (lg) URL. */
export function imageSrc(
  image: SizedImage | null | undefined,
  size: ImageSize,
): string | undefined {
  return image?.urls?.[size] ?? image?.url ?? undefined;
}
