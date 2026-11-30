"use client";

import { usePathname, useRouter } from "next/navigation";

/** Sends a signed-out visitor to sign in and back here afterwards. */
export function useSignIn() {
  const router = useRouter();
  const path = usePathname();
  return () => router.push(`/login?next=${encodeURIComponent(path)}`);
}
