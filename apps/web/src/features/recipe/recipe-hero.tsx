"use client";

import Image from "next/image";
import { type CSSProperties, type ReactNode, type RefObject, useEffect, useRef } from "react";

/** How far the recipe sheet starts up over the bottom of the photo, in px (Tailwind -mt-10). */
const SHEET_RADIUS = 28;

const clamp = (n: number) => Math.min(1, Math.max(0, n));

/**
 * The cover photo behind the recipe: it stays under the site header while the recipe sheet slides
 * up over it, drifting up at a third of the scroll speed and fading out; the sheet's round top
 * corners straighten on the way. The app does the same (docs/design.md, "Recipe page").
 */
export function RecipeHero({
  src,
  alt,
  width,
  height,
  children,
}: {
  src: string;
  alt: string;
  width: number;
  height: number;
  children: ReactNode;
}) {
  const root = useRef<HTMLDivElement>(null);
  const photo = useRef<HTMLDivElement>(null);
  useSheetScroll(root, photo);

  return (
    <div
      ref={root}
      className="-mx-3 -mt-4 sm:-mx-4 sm:-mt-8 print:mx-0 print:mt-0"
      style={SHEET_START}
    >
      <div
        ref={photo}
        data-testid="recipe-photo"
        className="sticky top-(--header-h,0px) z-0 h-[min(87vw,27.5rem)] overflow-hidden print:static print:h-auto"
      >
        <div className="size-full translate-y-(--photo-shift) opacity-(--photo-opacity) print:translate-y-0 print:opacity-100">
          <Image
            src={src}
            alt={alt}
            width={width}
            height={height}
            sizes="(min-width: 1152px) 1152px, 100vw"
            priority
            className="size-full object-cover print:max-h-[28rem] print:rounded-card"
          />
        </div>
      </div>
      <div className="relative z-10 -mt-10 rounded-t-(--sheet-radius) bg-bg px-3 pt-6 shadow-[0_-6px_20px_rgb(0_0_0/var(--sheet-shadow))] sm:px-4 print:mt-4 print:px-0 print:shadow-none">
        {children}
      </div>
    </div>
  );
}

/**
 * Drives the photo-behind-a-sheet scroll: sets `--photo-opacity`, `--photo-shift`,
 * `--sheet-radius` and `--sheet-shadow` on `root` as the page scrolls past `photo`. The recipe
 * page and the profile page share it (docs/design.md, "Recipe page").
 */
export function useSheetScroll(
  root: RefObject<HTMLElement | null>,
  photo: RefObject<HTMLElement | null>,
) {
  useEffect(() => {
    const el = root.current;
    if (!el) return;
    const header = document.querySelector<HTMLElement>("header");
    const still = window.matchMedia?.("(prefers-reduced-motion: reduce)");
    let frame = 0;
    const update = () => {
      frame = 0;
      const top = header?.offsetHeight ?? 0;
      const h = photo.current?.offsetHeight || 1;
      // How far the page has scrolled past where the photo rests.
      const s = Math.max(0, top - el.getBoundingClientRect().top);
      const left = 1 - clamp(s / (h * 0.76));
      el.style.setProperty("--header-h", `${top}px`);
      el.style.setProperty("--photo-opacity", String(1 - clamp(s / (h * 0.82))));
      el.style.setProperty("--photo-shift", still?.matches ? "0px" : `${-s * 0.35}px`);
      el.style.setProperty("--sheet-radius", `${SHEET_RADIUS * left}px`);
      el.style.setProperty("--sheet-shadow", String(0.12 * left));
    };
    const schedule = () => {
      if (!frame) frame = requestAnimationFrame(update);
    };
    update();
    window.addEventListener("scroll", schedule, { passive: true });
    window.addEventListener("resize", schedule);
    return () => {
      window.removeEventListener("scroll", schedule);
      window.removeEventListener("resize", schedule);
      if (frame) cancelAnimationFrame(frame);
    };
  }, [root, photo]);
}

/** Starting values for the custom properties `useSheetScroll` moves. */
export const SHEET_START = {
  "--photo-opacity": 1,
  "--photo-shift": "0px",
  "--sheet-radius": `${SHEET_RADIUS}px`,
  "--sheet-shadow": 0.12,
} as CSSProperties;
