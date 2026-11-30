import { useTranslations } from "next-intl";

const KNOWN = new Set([
  "vegetarian", "vegan", "gluten_free", "dairy_free", "nut_free",
  "egg_free", "low_carb", "kosher_meat", "kosher_dairy", "parve",
]);  // prettier-ignore

export function DietBadges({ flags }: { flags: string[] }) {
  const t = useTranslations("diet");
  if (!flags.length) return null;
  return (
    <ul className="flex flex-wrap gap-2">
      {flags.map((flag) => (
        <li
          key={flag}
          className="rounded-full bg-fresh-soft px-3 py-1 text-sm font-medium text-fresh"
        >
          {KNOWN.has(flag) ? t(flag as "vegan") : flag}
        </li>
      ))}
    </ul>
  );
}
