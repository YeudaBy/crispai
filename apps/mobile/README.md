# CrispAI Mobile

Flutter app for iOS and Android, phones and tablets. Hebrew (RTL) UI. Read [AGENTS.md](AGENTS.md) first.

## Status (PLAN phase 4)

Done in v0.1:
- Browse: trending / new / following feeds, search, saved recipes, my recipes.
- Sign in and sign up (email + password). Tokens live in the platform keychain/keystore and
  refresh automatically.
- Recipe page: servings scaler (scaled by the API in the reader's units), ingredient
  checklist, like and save.
- Cooking mode: full screen, screen kept awake, one step per page, the step's ingredients,
  several timers at once (stored as start time + duration), 64 dp buttons.
- Adaptive layout: bottom navigation on phones, a navigation rail on tablets and in landscape;
  recipe grids go from 1 to 5 columns; recipe and cooking screens become two-pane on tablets.

Not yet: offline library (Drift), editor, comments, push, local notifications for timers in
the background, Google/Apple sign-in, flavors, release pipeline.

## Run

```bash
cd apps/mobile
flutter pub get
flutter run                                              # against the staging API
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000   # local API from the Android emulator
```

## Check

```bash
flutter analyze
dart format --line-length 100 --set-exit-if-changed lib test
flutter test
dart run tool/smoke_api.dart            # reads live API data with the generated client
```

## API client

`packages/crispai_api` is generated from `apps/api/openapi.json` by
`tool/generate_api_client.sh` (openapi-generator `dart-dio` + built_value, run in Docker).
`make gen-clients` runs it. Never edit it by hand. Known generator gaps are patched by the
script; `recipesSearch` crashes on a null list parameter, so search builds its query in
`RecipeRepository`.
