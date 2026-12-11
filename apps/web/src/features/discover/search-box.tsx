import { useTranslations } from "next-intl";

/** Plain GET form to /search, so it works before (and without) JavaScript. */
export function SearchBox({
  placeholder,
  defaultValue,
}: {
  placeholder: string;
  defaultValue?: string;
}) {
  const t = useTranslations("search");
  return (
    <form action="/search" role="search" className="flex w-full max-w-xl gap-2">
      <label htmlFor="home-q" className="sr-only">
        {t("query")}
      </label>
      <input
        id="home-q"
        name="q"
        type="search"
        defaultValue={defaultValue}
        placeholder={placeholder}
        className="min-h-12 min-w-0 flex-1 rounded-card border border-line-strong bg-surface px-4 text-base placeholder:text-ink-muted sm:text-lg"
      />
      <button
        type="submit"
        className="min-h-12 shrink-0 rounded-card bg-accent px-5 font-semibold text-accent-ink transition-colors hover:bg-accent/90 sm:px-6"
      >
        {t("submit")}
      </button>
    </form>
  );
}
