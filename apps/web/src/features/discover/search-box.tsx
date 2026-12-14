import { useTranslations } from "next-intl";

import { Input } from "@/components/ui/input";
import { SearchIcon } from "@/components/icons";

/**
 * Plain GET form to /search, so it works before (and without) JavaScript. The search button is
 * a small icon inside the field, at its start, like the app's home.
 */
export function SearchBox({
  placeholder,
  defaultValue,
}: {
  placeholder: string;
  defaultValue?: string;
}) {
  const t = useTranslations("search");
  return (
    <form action="/search" role="search" className="relative w-full max-w-xl">
      <label htmlFor="home-q" className="sr-only">
        {t("query")}
      </label>
      <Input
        id="home-q"
        name="q"
        type="search"
        defaultValue={defaultValue}
        placeholder={placeholder}
        className="min-w-0 rounded-full ps-12 pe-5 sm:text-lg"
      />
      <button
        type="submit"
        aria-label={t("submit")}
        className="absolute inset-y-0 start-0 flex w-12 items-center justify-center rounded-full text-ink-muted outline-none transition-colors hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
      >
        <SearchIcon size={20} />
      </button>
    </form>
  );
}
