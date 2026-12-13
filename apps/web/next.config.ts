import type { NextConfig } from "next";
import createNextIntlPlugin from "next-intl/plugin";

const withNextIntl = createNextIntlPlugin("./src/i18n/request.ts");

const config: NextConfig = {
  output: "standalone",
  reactStrictMode: true,
  poweredByHeader: false,
  transpilePackages: ["@crispai/api-client"],
  images: {
    // Photos are already resized to WebP by the API worker (thumb 320, md 800, lg 1600). The
    // loader points each srcset width at the stored size that fits, so a small card never
    // downloads the 1600px photo and the web server never resizes anything.
    loader: "custom",
    loaderFile: "./src/lib/image-loader.ts",
    deviceSizes: [800, 1600],
    imageSizes: [320],
  },
};

export default withNextIntl(config);
