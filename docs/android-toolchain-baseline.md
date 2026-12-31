# Android toolchain baseline — t_24d03235

Recorded 2026-12-31T17:02:50-06:00 (Nostromo) for Kanban task `t_24d03235` (A1).
No app code changed; this is the toolchain + baseline gate only.

## Environment

| Item | Value |
|---|---|
| Flutter | 3.50.2 stable, Dart 3.14.2 (`/home/coreys/sdk/flutter`) |
| JDK | OpenJDK 21.0.13.1 (`/usr/lib/jvm/default`) |
| Android SDK root | `/home/coreys/Android/Sdk` (1.5 GB), set via `flutter config --android-sdk` |
| Licenses | All accepted (`sdkmanager --licenses`, `flutter doctor --android-licenses`) |

Note: `~/Android` was a dangling symlink to a removed cleanup target; replaced with a real directory. A duplicate `cmake/3.31.6-2` dir produced by sdkmanager was removed.

## Installed packages (`sdkmanager --list_installed`)

- cmdline-tools 19.0 (`cmdline-tools/latest`, `commandlinetools-linux-13114758_latest.zip`)
- platform-tools 37.0.3
- platforms;android-35 (rev 2) — as requested
- platforms;android-36 (rev 2) — also installed: Flutter 3.50.2 defaults `compileSdkVersion`/`targetSdkVersion` = 36, and `docs/dev-setup.md` requires SDK 36
- build-tools;28.0.3 (doctor requirement per dev-setup.md)
- build-tools;35.0.0
- build-tools;36.0.0
- ndk;29.0.13113456 (rc1) — matches `app/android/app/build.gradle.kts` `ndkVersion`
- cmake;3.31.6 — verified `cmake version 3.31.6`; matches `packages/sg_llama`/`sg_stt` Gradle `version '3.31.6'`
- cmake;3.22.1 — Gradle installs this per dev-setup.md

## `flutter doctor` (exit 0)

```
[✓] Flutter (Channel stable, 3.50.2)
[✓] Android toolchain - develop for Android devices (Android SDK version 36.0.0)
[✗] Chrome - develop for the web (Cannot find Chrome executable at google-chrome)
[✓] Linux toolchain - develop for Linux desktop
[✓] Connected device (1 available)
[✓] Network resources
! Doctor found issues in 1 category.
```

Gate reading: **Android toolchain OK**. The single ✗ is Chrome/web only — no Chrome installed, web is out of scope for this Android task. No device/AVD was required for the baseline.

## Baseline from `app/`

Commands (PATH includes `$HOME/sdk/flutter/bin`, `FLUTTER_SUPPRESS_ANALYTICS=true`):

```sh
cd app
flutter pub get    # exit 0, Got dependencies! (37 packages have newer versions incompatible with constraints)
flutter analyze    # exit 0
flutter test       # exit 0
```

| Check | Result |
|---|---|
| `flutter pub get` | exit 0 |
| `flutter analyze` | **0 issues** — "No issues found!" (1.7s) |
| `flutter test` | **25 passed, 0 failed** — "All tests passed!" (9 test files) |

`git status` clean after the run — no code or lockfile changes. Downstream work can treat analyze=0 / test=25 as the A1 baseline to compare against.