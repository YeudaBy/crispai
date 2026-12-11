import { type ClassValue, clsx } from "clsx";
import { extendTailwindMerge } from "tailwind-merge";

/** tailwind-merge that knows our own radii, so `rounded-card` and `rounded-full` replace each other. */
const twMerge = extendTailwindMerge({
  extend: { theme: { radius: ["card", "tile"] } },
});

/** shadcn/ui's class helper: conditional classes, with later Tailwind classes winning. */
export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}
