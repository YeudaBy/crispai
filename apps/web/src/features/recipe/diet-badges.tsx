import Link from "next/link";
import { useTranslations } from "next-intl";

import { hasTaxonomyIcon, TaxonomyIcon } from "@/components/taxonomy-icon";
import { landingPath } from "@/features/landing/landing";

const KNOWN = new Set([
  "vegetarian", "vegan", "gluten_free", "dairy_free", "nut_free",
  "egg_free", "low_carb", "kosher_meat", "kosher_dairy", "parve",
]); // prettier-ignore

/**
 * Dietary flags and tags as small pills. Each opens the recipes that share it: a flag its browse
 * page, a tag a search for it.
 */
export function DietBadges({ flags, tags = [] }: { flags: string[]; tags?: string[] }) {
  const t = useTranslations("diet");
  if (!flags.length && !tags.length) return null;
  const pill = "group inline-flex min-h-11 items-center outline-none print:min-h-0";
  const inner =
    "rounded-full px-3 py-1 text-sm font-medium transition-colors group-focus-visible:ring-2 group-focus-visible:ring-focus";
  return (
    <ul className="-my-2 flex flex-wrap gap-x-2">
      {flags.map((flag) => (
        <li key={flag}>
          <Link href={landingPath("diet", flag)} className={pill}>
            <span
              className={`${inner} inline-flex items-center gap-1 bg-fresh-soft text-fresh group-hover:bg-fresh group-hover:text-bg`}
            >
              {hasTaxonomyIcon(flag) ? (
                <TaxonomyIcon name={flag} mono className="-ms-1 size-5" />
              ) : null}
              {KNOWN.has(flag) ? t(flag as "vegan") : flag}
            </span>
          </Link>
        </li>
      ))}
      {tags.map((tag) => (
        <li key={tag}>
          <Link href={{ pathname: "/search", query: { q: tag } }} className={pill}>
            <span
              dir="auto"
              className={`${inner} bg-surface-2 text-ink-soft group-hover:bg-accent-soft group-hover:text-accent`}
            >
              #{tag}
            </span>
          </Link>
        </li>
      ))}
    </ul>
  );
}
