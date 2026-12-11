import { useTranslations } from "next-intl";

import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { SearchIcon } from "@/components/icons";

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
      <Input
        id="home-q"
        name="q"
        type="search"
        defaultValue={defaultValue}
        placeholder={placeholder}
        className="min-w-0 flex-1 rounded-full px-5 sm:text-lg"
      />
      <Button
        type="submit"
        size="icon"
        aria-label={t("submit")}
        className="size-11 shrink-0 rounded-full"
      >
        <SearchIcon size={22} />
      </Button>
    </form>
  );
}
