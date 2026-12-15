"use client";

import Image from "next/image";
import { type ReactNode, useRef } from "react";

import { SHEET_START, useSheetScroll } from "@/features/recipe/recipe-hero";

/**
 * The photo behind a profile, like the cover behind a recipe: it stays under the site header
 * while the profile sheet slides up over it, drifting and fading out. The member's banner fills
 * it; without one, their latest recipe photos sit side by side; with neither, a soft color.
 * See docs/design.md, "Profile".
 */
export function ProfileHero({
  banner,
  photos,
  children,
}: {
  banner: string | null;
  /** Recipe photos to use when there is no banner, newest first. Up to three are shown. */
  photos: string[];
  children: ReactNode;
}) {
  const root = useRef<HTMLDivElement>(null);
  const photo = useRef<HTMLDivElement>(null);
  useSheetScroll(root, photo);
  const mosaic = banner ? [] : photos.slice(0, 3);

  return (
    <div ref={root} className="-mx-3 -mt-4 sm:-mx-4 sm:-mt-8" style={SHEET_START}>
      <div
        ref={photo}
        data-testid="profile-photo"
        className="sticky top-(--header-h,0px) z-0 h-[min(62vw,20rem)] overflow-hidden"
      >
        <div className="size-full translate-y-(--photo-shift) opacity-(--photo-opacity)">
          {banner ? (
            // eslint-disable-next-line @next/next/no-img-element -- already resized by the API
            <img src={banner} alt="" className="size-full object-cover" />
          ) : mosaic.length > 0 ? (
            <div className="flex size-full gap-0.5 bg-bg">
              {mosaic.map((src) => (
                <div key={src} className="relative h-full flex-1">
                  <Image
                    src={src}
                    alt=""
                    fill
                    sizes={`${Math.round(100 / mosaic.length)}vw`}
                    priority
                    className="object-cover"
                  />
                </div>
              ))}
            </div>
          ) : (
            <div className="size-full bg-accent-soft" />
          )}
        </div>
      </div>
      <div className="relative z-10 -mt-10 rounded-t-(--sheet-radius) bg-bg px-3 pt-0 pb-6 shadow-[0_-6px_20px_rgb(0_0_0/var(--sheet-shadow))] sm:px-8">
        {children}
      </div>
    </div>
  );
}
