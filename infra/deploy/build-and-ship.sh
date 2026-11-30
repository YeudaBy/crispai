#!/usr/bin/env bash
# Build the api and web images on a developer machine (e.g. an Apple Silicon Mac) for
# linux/amd64, then stream them to the VPS over SSH. Nothing goes through a registry.
#
#   infra/deploy/build-and-ship.sh <ssh-host> [site-url]
#   infra/deploy/build-and-ship.sh bengate@51.158.119.107
#
# Then, on the VPS: ~/crispai/infra/deploy/deploy.sh
set -euo pipefail

HOST=${1:?usage: build-and-ship.sh <ssh-host> [site-url]}
SITE_URL=${2:-https://crispai.yeudaby.com:8443}
PLATFORM=${PLATFORM:-linux/amd64}

cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
SHA=$(git rev-parse --short HEAD)
[[ -z "$(git status --porcelain)" ]] || SHA="${SHA}-dirty"

echo "Building crispai-api:${SHA} (${PLATFORM})"
docker buildx build --platform "$PLATFORM" --load \
  -f infra/docker/api.Dockerfile -t "crispai-api:${SHA}" -t crispai-api:latest apps/api

echo "Building crispai-web:${SHA} (${PLATFORM}) for ${SITE_URL}"
docker buildx build --platform "$PLATFORM" --load \
  -f infra/docker/web.Dockerfile -t "crispai-web:${SHA}" -t crispai-web:latest \
  --build-arg "NEXT_PUBLIC_SITE_URL=${SITE_URL}" \
  --build-arg "NEXT_PUBLIC_API_URL=${SITE_URL}" \
  .

echo "Shipping to ${HOST}"
docker save "crispai-api:${SHA}" crispai-api:latest "crispai-web:${SHA}" crispai-web:latest \
  | gzip -1 | ssh "$HOST" 'gunzip | docker load'

echo "Done. On the VPS run: ~/crispai/infra/deploy/deploy.sh   (add --seed for demo data)"
