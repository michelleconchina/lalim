<!-- tara-schema: 1 -->
# Project
- Name: lalim
- Stack: flutter
- Secondary: —
- Languages: Dart
- State management: ChangeNotifier (`AppState` in `lib/app_state.dart`); `setState` for local screen state (`lib/screens/play_screen.dart`)
- UI framework: Widgets (Material)
- Architecture: flat: `lib/screens/`, `lib/widgets/`, plus `lib/app_state.dart`, `lib/models.dart`, `lib/theme.dart`
- Flavors / schemes / environments: `uat` (ID `com.michelleconchina.lalim.uat`, name "Lalim UAT") and `prod` (ID `com.michelleconchina.lalim`, name "Lalim"); default flavor `uat` (`pubspec.yaml`). Android `productFlavors` in `android/app/build.gradle.kts`; iOS schemes `uat`/`prod` with `<Debug|Release|Profile>-<flavor>` configs and `ios/Flutter/*-<flavor>.xcconfig`. Entrypoint `lib/main.dart`; simulator `iPhone 17 Pro`
- Firebase / backend services: none detected

# Commands
- run: `flutter run --flavor uat` (or `--flavor prod`; add `--release` for a build that runs without the Mac)
- test: `flutter test`
- analyze/lint: `flutter analyze`
- format: `dart format .`
- build-android: `flutter build apk --debug --flavor uat`
- build-ios: `flutter build ios --no-codesign --flavor uat`
- app icons and launch screen: `python3 tool/make_icon.py assets/icon`, then `dart run flutter_launcher_icons` (configs `flutter_launcher_icons-<flavor>.yaml`) and `dart run flutter_native_splash:create` (config `flutter_native_splash.yaml`; check it keeps `screenOrientation="portrait"` in AndroidManifest.xml)

# Conventions
- Lint rules come from `analysis_options.yaml`, which includes `flutter_lints` (`analysis_options.yaml`)
- Deck data is checked by unit tests: unique IDs and at least 12 cards per level per mode (`test/deck_test.dart`)
- Game content lives in `assets/decks/core.json` and is loaded at startup (`lib/app_state.dart`, `pubspec.yaml`)
- Local persistence only, via `shared_preferences`; no backend (`pubspec.yaml`)
- Screens go in `lib/screens/`, reusable widgets in `lib/widgets/` (folders)

# Protected files
- `.flutter-plugins-dependencies` (generated)
- `ios/Runner/GeneratedPluginRegistrant.*` (generated)
