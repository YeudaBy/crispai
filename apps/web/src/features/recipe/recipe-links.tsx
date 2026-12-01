import type { Schemas } from "@crispai/api-client";
import { useTranslations } from "next-intl";

import { FacebookIcon, InstagramIcon, LinkIcon, TiktokIcon, YoutubeIcon } from "@/components/icons";

type RecipeLink = Schemas["RecipeLink"];

const ICONS = {
  youtube: YoutubeIcon,
  tiktok: TiktokIcon,
  instagram: InstagramIcon,
  facebook: FacebookIcon,
  other: LinkIcon,
} as const;
const NAMES = {
  youtube: "YouTube",
  tiktok: "TikTok",
  instagram: "Instagram",
  facebook: "Facebook",
  other: "",
} as const;

/** The recipe's videos and posts: embedded players where the platform allows, links otherwise. */
export function RecipeLinks({ links, title }: { links: RecipeLink[]; title: string }) {
  const t = useTranslations("recipe");
  if (!links.length) return null;
  const embeds = links.filter((l) => l.embed_url);
  return (
    <section
      aria-labelledby="links-title"
      className="mt-10 flex flex-col gap-4 print:hidden"
      dir="rtl"
      lang="he"
    >
      <h2 id="links-title" className="text-2xl font-bold">
        {t("videos")}
      </h2>
      {embeds.length > 0 && (
        <ul className="grid gap-4 sm:grid-cols-2">
          {embeds.map((l) => (
            <li key={l.url} className="overflow-hidden rounded-card border border-line bg-surface">
              <iframe
                src={l.embed_url ?? undefined}
                title={`${title} · ${NAMES[l.platform]}`}
                loading="lazy"
                allow="encrypted-media; picture-in-picture; fullscreen"
                referrerPolicy="strict-origin-when-cross-origin"
                sandbox="allow-scripts allow-same-origin allow-popups allow-presentation"
                className={`w-full ${l.platform === "youtube" ? "aspect-video" : "aspect-[9/14]"}`}
              />
            </li>
          ))}
        </ul>
      )}
      <ul className="flex flex-wrap gap-2">
        {links.map((l) => {
          const Icon = ICONS[l.platform];
          return (
            <li key={l.url}>
              <a
                href={l.url}
                target="_blank"
                rel="noopener noreferrer nofollow ugc"
                className="inline-flex min-h-11 items-center gap-2 rounded-full border border-line bg-surface px-4 font-semibold hover:border-accent"
              >
                <Icon />
                {l.platform === "other"
                  ? new URL(l.url).hostname
                  : t("openOn", { platform: NAMES[l.platform] })}
              </a>
            </li>
          );
        })}
      </ul>
    </section>
  );
}
