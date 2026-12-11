import { ICON_GRID, TAXONOMY_ICONS, type TaxonomyIconKey } from "@/generated/taxonomy-icons";
import { cn } from "@/lib/utils";

/** Whether there is a drawing for this category, cuisine, dietary flag or difficulty code. */
export function hasTaxonomyIcon(key: string): key is TaxonomyIconKey {
  return Object.hasOwn(TAXONOMY_ICONS, key);
}

/**
 * The small drawing for a category, cuisine, dietary flag or difficulty, in the same fine line
 * as the default avatars: the thing in the current text colour, one detail in the accent.
 * Lines stay 1.5px at any size. Decorative: always show it next to its name. `mono` draws the
 * detail in the text colour too, for a coloured pill where the accent would clash.
 */
export function TaxonomyIcon({
  name,
  mono = false,
  className,
}: {
  name: TaxonomyIconKey;
  mono?: boolean;
  className?: string;
}) {
  const art = TAXONOMY_ICONS[name];
  const detail = mono ? undefined : "text-accent";
  return (
    <svg
      viewBox={`0 0 ${ICON_GRID} ${ICON_GRID}`}
      fill="none"
      strokeWidth={1.5}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden
      focusable="false"
      data-icon={name}
      className={cn("size-5 shrink-0", className)}
    >
      <g className={detail} fill="currentColor" stroke="none">
        {art.fill.map((d) => (
          <path key={d} d={d} />
        ))}
      </g>
      <g stroke="currentColor">
        {art.ink.map((d) => (
          <path key={d} d={d} vectorEffect="non-scaling-stroke" />
        ))}
      </g>
      <g className={detail} stroke="currentColor">
        {art.accent.map((d) => (
          <path key={d} d={d} vectorEffect="non-scaling-stroke" />
        ))}
      </g>
    </svg>
  );
}
