# Scribe Goblin

Scribe Goblin is a local-first session recorder and note-taking app for D&D 5e/5.5. The product is moving to one Flutter codebase for Android and iOS; the existing Kotlin app remains buildable in `legacy-android/` while Flutter parity is developed. No telemetry or crash reporting is used.

## Download

Latest Android APK: https://github.com/Sharkelot/scribe-goblin/releases/latest

Release assets are named `scribe-goblin-<tag>.apk`, plus a `.aab` and `SHA256SUMS.txt`. Betas are marked pre-release, so see https://github.com/Sharkelot/scribe-goblin/releases for all builds.

Requires Android 9+ (API 28+).

If you installed a debug or test build of Scribe Goblin before (for example from `flutter run` or a CI artifact), uninstall it first — Android refuses to update an app signed with a different key (INSTALL_FAILED_UPDATE_INCOMPATIBLE). Uninstalling removes that build's local data; export anything you need first.

To install:

1. Download the APK on your phone.
2. Open the APK.
3. When prompted, allow "Install unknown apps" for your browser or file manager (Settings → Apps → Special app access → Install unknown apps).
4. Tap Install.

Future releases update in place: install the newer APK over the old one; the same signing key keeps your data. Optionally verify the download with `sha256sum -c SHA256SUMS.txt`.

Google Play listing is not available yet; GitHub Releases is the official download for now.

## Development

Install Flutter stable and the Android SDK, then run the Flutter checks from `app/`:

```sh
cd app
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

See [docs/dev-setup.md](docs/dev-setup.md) for toolchain setup. The legacy Android build is `cd legacy-android && ./gradlew assembleDebug`. The glossary source is in `shared/knowledge-pack/`; run `scripts/sync_knowledge_pack.sh` after updating its generated JSON.

The one-command Flutter check is `cd app && flutter analyze && flutter test`.

### Release builds

Signing reads `app/android/key.properties` (gitignored) with `storePassword`, `keyPassword`, `keyAlias`, and `storeFile` (path to your `.jks`; relative paths resolve from `app/android/app/`). Without it, release builds fall back to the debug key — fine for local testing, not for distribution. Keystores (`*.jks`), `key.properties`, and `*.keystore` are gitignored; never commit them.

From `app/`:

```sh
flutter build apk --release       # app/build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release # app/build/app/outputs/bundle/release/app-release.aab
```

For smaller per-device APKs, run `flutter build apk --release --split-per-abi`, which produces `app-armeabi-v7a-release.apk`, `app-arm64-v8a-release.apk`, and `app-x86_64-release.apk` (most modern phones use `arm64-v8a`). Flutter adds an ABI offset to `versionCode` for split APKs.

CI: pushing a `v*` tag builds a signed APK and AAB and attaches them to a GitHub Release; running the Release workflow manually builds the same files as a workflow artifact only. Signing uses the repository secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, and `ANDROID_KEY_ALIAS`.

## License and privacy

The project is licensed under PolyForm Noncommercial 1.1.0; see [LICENSE](LICENSE). See [PRIVACY.md](PRIVACY.md) for storage, networking, export, and deletion details. No Wizards of the Coast branding is used; D&D references are nominative.
