import { cn } from "@/lib/utils";

const HAT =
  "M178 330L178 281.4A56 56 0 0 1 185.8 170A72 72 0 0 1 326.2 170A56 56 0 0 1 334 281.4L334 330Q334 344 320 344L192 344Q178 344 178 330Z";
const SPOON = [
  "M0 -74A28 38 0 1 1 0 2A28 38 0 1 1 0 -74Z",
  "M-10 -6C-9 30 -8 52 -7 70Q0 82 7 70C8 52 9 30 10 -6Z",
];
const LEAF = "M0 0C-50 -30 -50 -92 0 -128C50 -92 50 -30 0 0Z";
const RIB = "M0 -14C-6 -48 -5 -78 0 -98";

const BEHIND = {
  bg: "fill-bg stroke-bg",
  surface: "fill-surface stroke-surface",
  "surface-2": "fill-surface-2 stroke-surface-2",
  "accent-soft": "fill-accent-soft stroke-accent-soft",
} as const;

/**
 * Crispi's logo mark: a chef hat with a spoon and a green leaf. It is the same drawing as
 * `app/icon.svg` (512 grid), with the view box trimmed to the drawing so it sits centred, and
 * colours from the theme so it follows light and dark mode.
 *
 * The leaf is cut out of the hat with the colour behind it, so pass `on` when the mark sits on
 * something other than the page background. Below about 20px use `small`: a heavier hat line,
 * and the leaf without its thin centre line.
 */

export function BrandMark({
  className,
  on = "bg",
  small = false,
}: {
  className?: string;
  on?: keyof typeof BEHIND;
  small?: boolean;
}) {
  const stroke = small ? 42 : 30;
  return (
    <svg
      viewBox="95 102 310 310"
      aria-hidden="true"
      focusable="false"
      className={cn("size-8 shrink-0", className)}
    >
      <g transform="translate(-8 14)">
        <path
          d={HAT}
          className="fill-none stroke-accent"
          strokeWidth={stroke}
          strokeLinejoin="round"
        />
        <g transform="translate(250 262) rotate(28)" className="fill-accent">
          {SPOON.map((d) => (
            <path key={d} d={d} />
          ))}
        </g>
        <g transform="translate(312 384) rotate(40)">
          <path
            d={LEAF}
            className={BEHIND[on]}
            strokeWidth={stroke * 0.75}
            strokeLinejoin="round"
          />
          <path d={LEAF} className="fill-leaf" data-part="leaf" />
          {!small && (
            <path
              d={RIB}
              className={cn(BEHIND[on], "fill-none")}
              strokeWidth={9}
              strokeLinecap="round"
            />
          )}
        </g>
      </g>
    </svg>
  );
}
