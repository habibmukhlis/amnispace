# AmniSpace (Flutter / Dart)

Cross-platform Flutter port of the AmniSpace tracker app (Android, iOS, macOS, Windows, Linux, and Web).
The existing TypeScript PWA at the repository root remains intact as the lightweight web build.

## Data compatibility

Uses the exact same `version: 1` JSON schema (`ammispace-v1`) as the web PWA:
- Export JSON from **More → Export JSON** in either app and import it into the other.
- All data stays local on-device via `shared_preferences`.

## Setup

```bash
cd flutter
# Generate native platform runners once (android, ios, macos, windows, linux, web)
flutter create --platforms=android,ios,macos,windows,linux,web .
flutter pub get
flutter test
flutter run
```

## Add a new routine module

1. Create `lib/modules/<name>.dart` and define a `RoutineModule`.
2. Register it via `RoutineRegistry.register(...)` in `lib/main.dart`.
3. Per-date tick state is stored automatically under `state.routines`.

See `lib/modules/evening_block.dart` for an example.
