import type { NextConfig } from "next";
import createNextIntlPlugin from "next-intl/plugin";

const withNextIntl = createNextIntlPlugin("./src/i18n/request.ts");

const config: NextConfig = {
  output: "standalone",
  reactStrictMode: true,
  poweredByHeader: false,
  transpilePackages: ["@crispai/api-client"],
  images: {
    // Images are already resized to WebP variants by the API worker.
    unoptimized: true,
  },
};

export default withNextIntl(config);
