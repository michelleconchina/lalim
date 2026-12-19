<!-- tara-schema: 1 -->
# Project
- Name: lalim
- Stack: flutter
- Secondary: —
- Languages: Dart
- State management: ChangeNotifier (`AppState` in `lib/app_state.dart`); `setState` for local screen state (`lib/screens/play_screen.dart`)
- UI framework: Widgets (Material)
- Architecture: flat: `lib/screens/`, `lib/widgets/`, plus `lib/app_state.dart`, `lib/models.dart`, `lib/theme.dart`
- Flavors / schemes / environments: none (entrypoint `lib/main.dart`; iOS scheme `Runner`, simulator `iPhone 17 Pro`)
- Firebase / backend services: none detected

# Commands
- run: `flutter run`
- test: `flutter test`
- analyze/lint: `flutter analyze`
- format: `dart format .`
- build-android: `flutter build apk --debug`
- build-ios: `flutter build ios --no-codesign`

# Conventions
- Lint rules come from `analysis_options.yaml`, which includes `flutter_lints` (`analysis_options.yaml`)
- Deck data is checked by unit tests: unique IDs and at least 12 cards per level per mode (`test/deck_test.dart`)
- Game content lives in `assets/decks/core.json` and is loaded at startup (`lib/app_state.dart`, `pubspec.yaml`)
- Local persistence only, via `shared_preferences`; no backend (`pubspec.yaml`)
- Screens go in `lib/screens/`, reusable widgets in `lib/widgets/` (folders)

# Protected files
- `.flutter-plugins-dependencies` (generated)
- `ios/Runner/GeneratedPluginRegistrant.*` (generated)
