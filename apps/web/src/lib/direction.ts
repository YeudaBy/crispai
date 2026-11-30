/** Text direction for a BCP-47 language (recipes carry their own language). */
const RTL = new Set(["he", "ar", "fa", "ur", "yi"]);

export function textDirection(language: string): "rtl" | "ltr" {
  return RTL.has(language.split("-")[0]?.toLowerCase() ?? "") ? "rtl" : "ltr";
}

/** The UI is Hebrew-only for now (see docs/product-spec.md §9). */
export const UI_LOCALE = "he";
