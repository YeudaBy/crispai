import { cn } from "@/lib/utils";

/**
 * A catalog ingredient's drawing on a light tile. The drawings are made for a light background,
 * so the tile stays light in dark mode too. Decorative: the ingredient's name always sits next to it.
 */
export function IngredientPicture({
  src,
  className,
}: {
  src: string | null | undefined;
  className?: string;
}) {
  if (!src) return null;
  return (
    <span
      aria-hidden
      className={cn(
        "inline-flex size-9 shrink-0 items-center justify-center rounded-lg bg-[#fbf4e6] p-1 ring-1 ring-black/5",
        className,
      )}
    >
      {/* eslint-disable-next-line @next/next/no-img-element -- a small SVG drawing served by the API */}
      <img
        src={src}
        alt=""
        width={28}
        height={28}
        loading="lazy"
        decoding="async"
        className="size-full"
      />
    </span>
  );
}
