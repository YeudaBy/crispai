"use client";

/**
 * next/image loader for CrispAI photos. The API already stores every photo in three WebP sizes
 * (thumb 320px, md 800px, lg 1600px, by their long side), so instead of resizing on the web
 * server we point each srcset entry at the smallest stored size that is at least that wide.
 * Anything that isn't one of those files (static assets, other hosts) is returned as is.
 */

export const STORED_WIDTHS = { thumb: 320, md: 800, lg: 1600 } as const;

const VARIANT = /\/(thumb|md|lg)\.webp$/;

export function variantFor(width: number): keyof typeof STORED_WIDTHS {
  if (width <= STORED_WIDTHS.thumb) return "thumb";
  if (width <= STORED_WIDTHS.md) return "md";
  return "lg";
}

export default function imageLoader({ src, width }: { src: string; width: number }): string {
  const match = VARIANT.exec(src);
  if (!match) return src;
  return src.slice(0, match.index) + `/${variantFor(width)}.webp`;
}
