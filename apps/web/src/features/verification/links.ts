/** Splits the links box into one link per line, adding https:// where it was left out. */
export function parseLinks(value: string): string[] {
  return value
    .split(/[\s,]+/)
    .map((link) => link.trim())
    .filter(Boolean)
    .map((link) => (/^https?:\/\//i.test(link) ? link : `https://${link}`));
}
