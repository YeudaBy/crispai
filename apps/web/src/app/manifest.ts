import type { MetadataRoute } from "next";

/** Installable web app (PLAN 2.6). Offline reading: `public/sw.js`. */
export default function manifest(): MetadataRoute.Manifest {
  return {
    name: "CrispAI",
    short_name: "CrispAI",
    description: "מתכונים שבאמת מבשלים מהם",
    lang: "he",
    dir: "rtl",
    start_url: "/",
    display: "standalone",
    background_color: "#f6f1e7",
    theme_color: "#b5381f",
    icons: [{ src: "/icon.svg", sizes: "any", type: "image/svg+xml" }],
  };
}
