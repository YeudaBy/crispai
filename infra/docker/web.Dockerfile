# syntax=docker/dockerfile:1.7
# Build from the repo root (the web app needs the pnpm workspace):
#   docker build -f infra/docker/web.Dockerfile . -t crispai-web \
#     --build-arg NEXT_PUBLIC_SITE_URL=https://example.com --build-arg NEXT_PUBLIC_API_URL=https://example.com
# NEXT_PUBLIC_* values are inlined at build time, so an image is tied to one site URL.

ARG NODE_VERSION=22

# ── Build: install the workspace slice for `web`, then `next build` ──
FROM node:${NODE_VERSION}-alpine AS build
ENV PNPM_HOME=/pnpm \
    PATH=/pnpm:$PATH \
    NEXT_TELEMETRY_DISABLED=1
RUN corepack enable
WORKDIR /repo

# Manifests first so the dependency layer is cached across source changes.
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY apps/web/package.json apps/web/
COPY packages/api-client-ts/package.json packages/api-client-ts/
RUN --mount=type=cache,id=pnpm-store,target=/pnpm/store \
    pnpm install --frozen-lockfile --filter web...

COPY tsconfig.base.json ./
COPY packages/api-client-ts packages/api-client-ts
COPY apps/web apps/web

ARG NEXT_PUBLIC_SITE_URL
ARG NEXT_PUBLIC_API_URL
RUN test -n "$NEXT_PUBLIC_SITE_URL" && test -n "$NEXT_PUBLIC_API_URL" \
    && pnpm --filter web build \
    && test -f apps/web/.next/standalone/apps/web/server.js

# ── Runtime: standalone server only, non-root ───────────────────
FROM node:${NODE_VERSION}-alpine AS runtime
ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    PORT=3000 \
    HOSTNAME=0.0.0.0
WORKDIR /app
COPY --from=build --chown=node:node /repo/apps/web/.next/standalone ./
COPY --from=build --chown=node:node /repo/apps/web/.next/static ./apps/web/.next/static
# The standalone output leaves out public/ (icons, sw.js, og image, chat wallpaper); serve it too.
COPY --from=build --chown=node:node /repo/apps/web/public ./apps/web/public
USER node
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=3s --start-period=15s \
    CMD ["wget", "-q", "--spider", "http://127.0.0.1:3000/"]
CMD ["node", "apps/web/server.js"]
