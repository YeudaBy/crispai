/** Social profile links: one per network, stored as `{label: network, url}` on the user. */
export const NETWORKS = ["instagram", "tiktok", "youtube", "facebook", "website"] as const;
export type Network = (typeof NETWORKS)[number];

const BASE: Record<Exclude<Network, "website">, (handle: string) => string> = {
  instagram: (h) => `https://www.instagram.com/${h}`,
  tiktok: (h) => `https://www.tiktok.com/@${h}`,
  youtube: (h) => `https://www.youtube.com/@${h}`,
  facebook: (h) => `https://www.facebook.com/${h}`,
};

/** A full URL, or a handle ("@noa.cooks") turned into the network's profile URL. */
export function socialUrl(network: Network, value: string): string | null {
  const v = value.trim();
  if (!v) return null;
  if (/^https?:\/\//i.test(v)) return v.slice(0, 300);
  if (network === "website") return /^[\w.-]+\.\w{2,}/.test(v) ? `https://${v}` : null;
  const handle = v.replace(/^@/, "");
  return /^[\w.]{1,60}$/.test(handle) ? BASE[network](handle) : null;
}

export function linkFor(links: { label: string; url: string }[], network: Network): string {
  return links.find((l) => l.label === network)?.url ?? "";
}
