# Setup

## Dependencies

Run these commands from the folder that contains `pubspec.yaml`:

```powershell
flutter pub get
dart format .
flutter analyze
flutter test
```

## Offline demonstration

```powershell
flutter run --dart-define=USE_FAKES=true
```

Fake sign-in credentials:

- Username: `demo`
- Password: `demo`

The fake catalogue and collection use deterministic in-memory data. This mode does not require a network connection.

## Real services

The public catalogue uses countries.dev, a keyless REST Countries-compatible API (restcountries.com v3.1 was deprecated by its provider; see TEAM.md). Authentication uses DummyJSON `/auth/login`. The collection requires a CRUD resource named `trips` on MockAPI.io or a local Mockoon/json-server instance — **not provisioned yet**: create it, then replace `YOUR_ID.mockapi.io` in `env/prod.json`. Until then, use fake mode (above) for the collection.

Set `COLLECTION_HOST` to the host only, without `https://` or a path. Set `COLLECTION_BASE_PATH` to the collection API prefix. Example:

```powershell
flutter run --dart-define=COLLECTION_HOST=YOUR_ID.mockapi.io --dart-define=COLLECTION_BASE_PATH=/api/v1
```

The production build reads `env/prod.json`. Replace `YOUR_ID.mockapi.io` with the host created for your team before building a release.

## Platform setup

The Android camera permission and the iOS `NSCameraUsageDescription` / `NSPhotoLibraryUsageDescription` usage strings are declared (main manifest + `Info.plist`), and the main manifest contains INTERNET. Keep any local cleartext HTTP exception limited to the Android debug manifest; the release environment must use HTTPS (all hosts above are HTTPS).

## Android application ID

The application ID is `kz.kbtu.aiganymbakyt.lab02` (namespace and applicationId in `android/app/build.gradle.kts`, verified in the 1.0.1 release build).

## Release signing

A signing keystore was generated for this project (`android/app/upload-keystore.jks`, alias `lab02`) with `key.properties` next to it; both are gitignored and **must be backed up privately** — losing them means losing the ability to update the signed app. `docs/keytool_printcert.txt` holds the certificate fingerprints. `build.gradle.kts` signs release builds with this key when `key.properties` exists and falls back to debug keys on a clone without it. Never share the keystore or passwords, and never commit either file. Symbols for 1.0.1 are archived in `build/symbols/1.0.1/` (gitignored build output; copy it somewhere safe).
