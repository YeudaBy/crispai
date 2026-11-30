"use client";

import { useCallback } from "react";

import { readStoredJson, useStoredJson, writeStored } from "./local-store";

const EMPTY: readonly string[] = [];
const parseList = (value: unknown): readonly string[] =>
  Array.isArray(value) ? value.filter((v): v is string => typeof v === "string") : EMPTY;

/** A set of ids persisted per viewer (e.g. checked ingredients). */
export function useStoredSet(key: string) {
  const list = useStoredJson(key, parseList, EMPTY);
  const toggle = useCallback(
    (value: string) => {
      const current = new Set(readStoredJson(key, parseList, EMPTY));
      if (current.has(value)) current.delete(value);
      else current.add(value);
      writeStored(key, current.size ? JSON.stringify([...current]) : null);
    },
    [key],
  );
  const clear = useCallback(() => writeStored(key, null), [key]);
  return { values: new Set(list), toggle, clear };
}
