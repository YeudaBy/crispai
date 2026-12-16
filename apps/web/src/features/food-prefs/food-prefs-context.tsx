"use client";

import { useQuery } from "@tanstack/react-query";
import { createContext, type ReactNode, useContext } from "react";

import { browserApi } from "@/lib/api/browser";

import type { FoodPreferences } from "./model";

export const FOOD_PREFS_QUERY = ["me", "food-preferences"] as const;

const SignedIn = createContext(false);

/** Lets cards and recipe pages read the viewer's food preferences, fetched once per visit. */
export function FoodPrefsProvider({
  signedIn,
  children,
}: {
  signedIn: boolean;
  children: ReactNode;
}) {
  return <SignedIn.Provider value={signedIn}>{children}</SignedIn.Provider>;
}

/** The viewer's food preferences, or null when signed out or not loaded. */
export function useFoodPrefs(): FoodPreferences | null {
  const signedIn = useContext(SignedIn);
  const { data } = useQuery({
    queryKey: FOOD_PREFS_QUERY,
    enabled: signedIn,
    staleTime: 5 * 60_000,
    retry: false,
    queryFn: async () => (await browserApi.GET("/v1/me/food-preferences")).data ?? null,
  });
  return data ?? null;
}
