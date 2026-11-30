import type { MetadataRoute } from "next";

/** Installable web app (PLAN 2.6). Offline reading comes with the service worker later. */
export default function manifest(): MetadataRoute.Manifest {
  return {
    name: "CrispAI",
    short_name: "CrispAI",
    description: "מתכונים שבאמת מבשלים מהם",
    lang: "he",
    dir: "rtl",
    start_url: "/",
    display: "standalone",
    background_color: "#fdf7f0",
    theme_color: "#7d5235",
    icons: [{ src: "/icon.svg", sizes: "any", type: "image/svg+xml" }],
  };
}
