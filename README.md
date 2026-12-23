# RETROVERSE — Glass Arcade Edition

A Flutter retro-arcade launcher prototype with a screenshot-inspired portrait layout, neon lighting, layered glass panels, tactile 3D-style buttons, an original playable mini-game demo, game library, favorites, and a ROM file import shelf.

## Important feature status

- **Included and runnable:** Flutter UI, home/library/favorites screens, glass controller visuals, touch feedback, Pixel Dash mini-game demo, ROM file picker and in-session imported-file list.
- **Not included yet:** a real NES/GBA/SNES/Sega emulator core. The ROM shelf currently imports/selects files and displays their names; it does **not** execute ROMs. Actual emulation requires a native frontend and compatible, legally distributable Libretro cores, Android ABI builds, audio/video/input bridging, lifecycle handling, and testing on devices.
- **Built-in game catalog:** Pixel Dash is the playable original demo in this starter. Other catalog entries are visual launcher concepts, not six finished games. They can be implemented as separate original games in later iterations.
- No commercial ROMs, BIOS files, or third-party emulator binaries are bundled.

The project deliberately avoids claiming that imported ROMs already run. Libretro core licensing and each core's distribution terms must be checked before bundling anything.

## Requirements

- Flutter SDK (stable channel; Dart 3.3+)
- Git
- Android SDK / Android build tools (GitHub Actions can build the APK in the cloud)

## Run locally

This repository keeps the generated Android platform folder out of the ZIP to avoid pinning an outdated Gradle wrapper. Generate it once using Flutter:

```bash
flutter create --platforms=android --org com.retroverse --project-name retroverse ./platform_seed
cp -R ./platform_seed/android ./android
rm -rf ./platform_seed
flutter pub get
flutter analyze
flutter run
```

The temporary `platform_seed` folder is used only to generate a fresh Android Gradle project; copying only its `android/` folder keeps the supplied `lib/main.dart` and `pubspec.yaml` intact. On Windows, create the seed project with the same `flutter create` command, then copy `platform_seed\android` into the project root as `android` using File Explorer, and delete `platform_seed`.

Build a release APK:

```bash
flutter build apk --release
```

APK output:

`build/app/outputs/flutter-apk/app-release.apk`

## GitHub setup (no Android Studio required)

1. Create a new empty GitHub repository named `retroverse`.
2. Upload the contents of this ZIP to the repository root (not the ZIP itself).
3. Open **Actions** and enable workflows if GitHub asks.
4. Open the **Build Android APK** workflow and click **Run workflow**, or push a commit to `main`.
5. When the run finishes, open its summary and download the `RETROVERSE-Android-APK` artifact.
6. Extract the artifact ZIP and install the APK on your Android phone. Allow installation from that source if Android asks.

The workflow creates the Android platform folder on the GitHub runner, resolves dependencies, runs static analysis, builds the APK, and uploads it.

## GitHub Actions build

Workflow: `.github/workflows/android.yml`

The build uses the official Flutter setup action and uploads the generated APK as a workflow artifact. First build may take several minutes.

## Project structure

```text
RETROVERSE/
├── .github/workflows/android.yml
├── lib/main.dart
├── pubspec.yaml
├── analysis_options.yaml
├── .gitignore
└── README.md
```

## Next phase: real console emulation

Recommended architecture:

1. Keep the Flutter UI and controller as the frontend.
2. Add an Android native Libretro frontend (C/C++ through the NDK) or a maintained, auditable Flutter FFI bridge.
3. Build each selected core for supported Android ABIs (`arm64-v8a`, optionally `armeabi-v7a`).
4. Bridge video frames, audio buffers, input events, save states, pause/resume and app lifecycle.
5. Add per-core license notices and only distribute cores where redistribution is permitted.
6. Test frame pacing, audio latency, rotation, background/resume and controller mapping on physical devices.

Useful references:
- Flame (optional engine for expanding original built-in games): https://pub.dev/packages/flame
- Libretro API overview: https://docs.libretro.com/development/cores/developing-cores/
- Flutter Android release builds: https://docs.flutter.dev/deployment/android

## Troubleshooting

- `flutter: command not found`: install Flutter SDK and add its `bin` directory to PATH.
- Android licenses: run `flutter doctor --android-licenses` on a local machine with Android SDK installed.
- Dependency resolution: run `flutter clean`, then `flutter pub get`.
- File picker permission or behavior: test on a real Android device; Android's system document picker may behave differently on emulators.
- If GitHub workflow fails, open the failed step log and share it; don't randomly change Gradle versions.
