#!/usr/bin/env bash
# Copy the Tabler icons the app uses into assets/icons with thin (1.5) strokes, matching the
# web (apps/web/src/components/icons.tsx). Source: the @tabler/icons package installed by pnpm.
# Add a name to ICONS and rerun to use a new icon.
set -euo pipefail
cd "$(dirname "$0")/.."
SRC=$(ls -d ../../node_modules/.pnpm/@tabler+icons@*/node_modules/@tabler/icons/icons | head -1)
OUTLINE=(home search bookmark user heart clock chef-hat soup star x plus minus player-play
  player-pause alarm-plus confetti logout settings share brand-instagram brand-tiktok
  brand-youtube brand-facebook brand-x world link circle-check adjustments-horizontal
  tools-kitchen-2 pencil trash notes cloud-off flag dots-vertical ban alert-circle sun moon eye eye-off arrow-right arrow-left
  device-mobile chevron-down check egg-fried meat salad bowl bread cake cookie glass-full bottle
  layout-grid rosette-discount-check photo video flame bell
  shopping-cart shopping-cart-plus archive git-fork folders lock message-circle square-rounded-plus
  arrow-narrow-left arrow-narrow-right clock-bolt users trending-up sparkles mood-plus chart-bar
  arrows-sort)
FILLED=(heart bookmark star home user)
rm -rf assets/icons && mkdir -p assets/icons
for name in "${OUTLINE[@]}"; do
  sed 's/stroke-width="2"/stroke-width="1.5"/' "$SRC/outline/$name.svg" > "assets/icons/$name.svg"
done
for name in "${FILLED[@]}"; do
  cp "$SRC/filled/$name.svg" "assets/icons/$name-filled.svg"
done
echo "$(ls assets/icons | wc -l | tr -d ' ') icons in assets/icons"
