// Plain module (no "use client"): the server search page validates params with these, and a value
// exported from a client module reaches the server only as a client reference.

export const DIFFICULTIES = ["easy", "medium", "hard"] as const;
export const TIMES = [15, 30, 45, 60, 120];
export const SORTS = ["popular", "rating", "quick", "new", "trending"] as const;
export type Sort = (typeof SORTS)[number];
export const DEFAULT_SORT: Sort = "popular";

export function parseSort(value: string): Sort {
  return (SORTS as readonly string[]).includes(value) ? (value as Sort) : DEFAULT_SORT;
}
