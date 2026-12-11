#!/usr/bin/env bash
# Regenerate the Dart API client from apps/api/openapi.json (ADR-0006: openapi-generator,
# dart-dio with built_value). Runs openapi-generator in Docker, so no Java install is needed.
# Output: packages/crispai_api (a path dependency of the app). Never edit it by hand; change the
# API schemas and run `make gen-clients`.
set -euo pipefail
cd "$(dirname "$0")/.."
REPO_DIR=$(cd ../.. && pwd)
GENERATOR_VERSION=7.17.0
OUT=packages/crispai_api

rm -rf "$OUT"
docker run --rm -u "$(id -u):$(id -g)" \
  -v "$REPO_DIR/apps/api:/spec:ro" \
  -v "$PWD/packages:/out" \
  "openapitools/openapi-generator-cli:v${GENERATOR_VERSION}" generate \
  -i /spec/openapi.json \
  -g dart-dio \
  -o /out/crispai_api \
  --additional-properties=pubName=crispai_api,pubAuthor=CrispAI \
  --global-property=apiTests=false,modelTests=false,apiDocs=false,modelDocs=false \
  > /dev/null 2>&1

cd "$OUT"
# Known generator gaps, patched mechanically after every run:
# - the template targets Dart 3.5; the built_value generator needs 3.8+.
# - object-valued schema defaults (RecipeIn.servings/times/source) are rendered as invalid
#   Dart map literals; drop them (the API applies the same defaults server-side).
sed -i.bak "s/sdk: '>=3.5.0 <4.0.0'/sdk: '^3.8.0'/" pubspec.yaml
sed -i.bak -E '/^      \.\.(servings|times|source_) = \{/d' lib/src/model/recipe_in.dart
# - an enum query parameter's default (admin reports' `queue`) is rendered as a bare,
#   undefined name; drop it (the API applies the same default).
sed -i.bak -E 's/^(    [A-Z][A-Za-z]*\? [a-zA-Z]+) = [a-z][A-Za-z]*,$/\1,/' lib/src/api/*.dart
rm -f pubspec.yaml.bak lib/src/model/recipe_in.dart.bak lib/src/api/*.dart.bak
flutter pub get > /dev/null
dart run build_runner build --delete-conflicting-outputs > /dev/null
dart analyze --no-fatal-warnings lib > /dev/null
echo "Generated $OUT"
