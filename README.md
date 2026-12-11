# TMOCA Virtual Tour (demo)

A Flutter Android app for a Street View-style virtual tour of the Tehran Museum of Contemporary Art. Demo build: floor 1 uses real 360° captures from inside the museum; names, artworks and other floors are still TODO placeholders.

- **Login:** any valid Iranian mobile number (`09xxxxxxxxx`), then OTP **`123456`**. No SMS is sent.
- **Content:** `assets/tour/tour.json` + `assets/tour/assets_manifest.json`. See `docs/CONTENT_GUIDE.md`.
- **Architecture:** `lib/domain` (models, pure Dart), `lib/data` (loading, cache, settings), `lib/presentation` (Riverpod + go_router UI).
- **Renderer:** `panorama_viewer`; see `docs/adr/001-panorama-renderer.md`.

## Run

```
flutter pub get
flutter run                                   # debug, on a connected device
flutter run --dart-define=TOUR_URL=https://…/tour.json   # remote tour
```

## Check

```
flutter analyze
flutter test
dart run tools/validate_content.dart
flutter test integration_test/tour_walk_test.dart      # needs a device or emulator
```

## Release build

```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

Release signing currently uses the debug key. Add a real keystore before publishing.
