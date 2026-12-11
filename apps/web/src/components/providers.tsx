"use client";

import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { Direction } from "radix-ui";
import { useState, type ReactNode } from "react";

export function Providers({ children }: { children: ReactNode }) {
  const [client] = useState(
    () =>
      new QueryClient({
        defaultOptions: { queries: { staleTime: 60_000, retry: 1, refetchOnWindowFocus: false } },
      }),
  );
  // Radix menus, selects and radio groups read the direction from here for arrow keys and
  // placement; the UI is Hebrew, right to left.
  return (
    <Direction.Provider dir="rtl">
      <QueryClientProvider client={client}>{children}</QueryClientProvider>
    </Direction.Provider>
  );
}
