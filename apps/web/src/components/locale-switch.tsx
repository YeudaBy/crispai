"use client";

import { useParams } from "next/navigation";

import { Link, usePathname } from "@/i18n/navigation";

export function LocaleSwitch({ current, label }: { current: string; label: string }) {
  const pathname = usePathname();
  const params = useParams();
  const target = current === "he" ? "en" : "he";
  return (
    <Link
      // eslint-disable-next-line @typescript-eslint/no-explicit-any -- dynamic params pass through unchanged
      href={{ pathname, params } as any}
      locale={target}
      lang={target}
      className="inline-flex min-h-11 items-center rounded-full border border-line px-4 text-sm font-medium hover:bg-surface-2"
    >
      {label}
    </Link>
  );
}
