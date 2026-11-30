# AGENTS.md: `apps/mobile`

Flutter app for iOS and Android. Read the [root AGENTS.md](../../AGENTS.md) first.

## Stack
Flutter stable (pinned in `.fvmrc`) · Riverpod (codegen) · go_router · Dio + generated OpenAPI client · freezed / json_serializable · Drift (offline) · flutter_secure_storage · wakelock_plus · flutter_local_notifications · firebase_messaging · sentry_flutter.

## Commands (from `apps/mobile`)
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --flavor dev --dart-define-from-file=env/dev.json
flutter analyze
dart format --line-length 100 --set-exit-if-changed .
flutter test
flutter test --update-goldens   # only when the visual change is intended
```

## Structure
```
lib/
├── main_dev.dart / main_staging.dart / main_prod.dart
├── app/                    # App widget, router, theme
├── core/                   # network (dio, auth interceptor), storage, l10n, utils
├── api/generated/          # GENERATED: do not edit
└── features/<feature>/
    ├── data/               # repositories (remote + local Drift), DTO ↔ domain mappers
    ├── domain/             # freezed entities, pure logic
    └── presentation/       # screens, widgets, riverpod providers
```

## Rules
- Widgets contain no business logic. Logic lives in providers and notifiers, data access in repositories.
- Use generated API models only at the data layer. Map them to domain entities so that API changes do not spread through the app.
- **Offline first** for saved recipes and drafts. Repositories read from local storage first, then refresh from the network. Writes go through the sync queue.
- **Cooking mode:** enable wakelock on enter and disable it on exit. Use immersive mode. Each timer schedules a **local notification for its end time** and is stored as `started_at + duration`. Minimum hit target is 64 dp. There are golden tests for LTR, RTL, light, dark and high-contrast.
- Use `Directionality`-aware widgets (`EdgeInsetsDirectional`, `AlignmentDirectional`). Never hard-code left or right.
- Every UI string lives in `app_he.arb`. The UI is Hebrew-only (RTL) for now. Recipe content uses the recipe's own `language` and direction.
- Tokens live in `flutter_secure_storage` only, never in shared preferences or logs.
- Do not edit `*.g.dart`, `*.freezed.dart` or `lib/api/generated/**` by hand. Regenerate them.
