"use client";

import type { CSSProperties } from "react";
import { Toaster as Sonner, type ToasterProps } from "sonner";

/**
 * shadcn/ui Sonner: toasts that pop in at the top, can be swiped aside, and are read out by
 * screen readers. Colours come from our tokens, so they follow the light and dark themes.
 */
function Toaster(props: ToasterProps) {
  return (
    <Sonner
      dir="rtl"
      position="top-center"
      swipeDirections={["left", "right", "top"]}
      richColors
      closeButton
      className="toaster group"
      style={
        {
          "--normal-bg": "var(--surface)",
          "--normal-text": "var(--ink)",
          "--normal-border": "var(--line)",
          "--error-bg": "var(--surface)",
          "--error-text": "var(--danger)",
          "--error-border": "var(--danger)",
          "--success-bg": "var(--fresh-soft)",
          "--success-text": "var(--ink)",
          "--success-border": "var(--fresh-soft)",
          "--border-radius": "var(--radius-card)",
          fontFamily: "var(--font-sans)",
        } as CSSProperties
      }
      toastOptions={{ classNames: { toast: "text-base", title: "font-medium" } }}
      {...props}
    />
  );
}

export { Toaster };
