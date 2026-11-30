const UUID = /^([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})(?:-(.*))?$/i;

/** `/r/{id}-{slug}` -> { id, slug }. The id is canonical; the slug is cosmetic. */
export function parseRecipeParam(param: string): { id: string; slug: string | null } | null {
  const match = UUID.exec(decodeURIComponent(param));
  if (!match?.[1]) return null;
  return { id: match[1].toLowerCase(), slug: match[2] ?? null };
}

export function recipePath(recipe: { id: string; slug: string }): `/r/${string}` {
  return `/r/${recipe.id}-${recipe.slug}`;
}
