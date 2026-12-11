import { recipePath } from "./params";

/**
 * Images the API draws for a recipe (`/v1/recipes/{id}/share-image/{variant}`), served from the
 * recipe's own URL so crawlers and chat apps see them on the site's domain.
 *
 * - `card`: 1200 × 630 link preview with the title over the cover photo (or a branded card).
 * - `16x9`, `4x3`, `1x1`: clean crops of the cover, the three ratios Google asks for on recipes.
 */
export const SHARE_IMAGES = {
  card: { file: "card.jpg", width: 1200, height: 630 },
  "16x9": { file: "16x9.jpg", width: 1200, height: 675 },
  "4x3": { file: "4x3.jpg", width: 1200, height: 900 },
  "1x1": { file: "1x1.jpg", width: 1200, height: 1200 },
} as const;

export type ShareVariant = keyof typeof SHARE_IMAGES;

export const PHOTO_CROPS = ["16x9", "4x3", "1x1"] as const satisfies readonly ShareVariant[];

type ShareRecipe = {
  id: string;
  slug: string;
  version: number;
  status: string;
  visibility: string;
};

/** The API draws these only for published recipes that anyone with the link may open. */
export function hasShareImages(recipe: ShareRecipe): boolean {
  return recipe.status === "published" && recipe.visibility !== "private";
}

/** Site path of a share image. The version changes the URL when the recipe changes. */
export function shareImagePath(recipe: ShareRecipe, variant: ShareVariant): string {
  return `${recipePath(recipe)}/images/${SHARE_IMAGES[variant].file}?v=${recipe.version}`;
}

export function variantForFile(file: string): ShareVariant | null {
  const entry = Object.entries(SHARE_IMAGES).find(([, image]) => image.file === file);
  return entry ? (entry[0] as ShareVariant) : null;
}
