import type { MetadataRoute } from "next";

/** Installable web app (PLAN 2.6). Offline reading: `public/sw.js`. */
export default function manifest(): MetadataRoute.Manifest {
  return {
    name: "CrispAI",
    short_name: "CrispAI",
    description: "מתכונים לבישול ולאפייה",
    lang: "he",
    dir: "rtl",
    start_url: "/",
    display: "standalone",
    background_color: "#fbfbfa",
    theme_color: "#b5381f",
    icons: [
      { src: "/icon.svg", sizes: "any", type: "image/svg+xml" },
      { src: "/icon-192.png", sizes: "192x192", type: "image/png" },
      { src: "/icon-512.png", sizes: "512x512", type: "image/png" },
      // Full-bleed tile with the drawing inside the safe circle, for Android's shaped icons.
      { src: "/icon-maskable-512.png", sizes: "512x512", type: "image/png", purpose: "maskable" },
    ],
  };
}
