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

The public catalogue uses REST Countries API v3.1. Authentication uses DummyJSON `/auth/login`. The collection requires a CRUD resource named `trips` on MockAPI.io or a local Mockoon/json-server instance.

Set `COLLECTION_HOST` to the host only, without `https://` or a path. Set `COLLECTION_BASE_PATH` to the collection API prefix. Example:

```powershell
flutter run --dart-define=COLLECTION_HOST=YOUR_ID.mockapi.io --dart-define=COLLECTION_BASE_PATH=/api/v1
```

The production build reads `env/prod.json`. Replace `YOUR_ID.mockapi.io` with the host created for your team before building a release.

## Platform setup

Keep the `android/` and `ios/` folders created by `flutter create`. Add the Android camera permission and the iOS `NSCameraUsageDescription` usage string for the profile-photo flow. Confirm that the main Android manifest contains the INTERNET permission. Keep any local cleartext HTTP exception limited to the Android debug manifest; the release environment must use HTTPS.

## Android application ID

The project was created with organization `kz.kbtu.aiganymbakyt` and project name `lab02`. The expected application ID is `kz.kbtu.aiganymbakyt.lab02`. Verify it in the generated Android Gradle configuration before release.

## Release work still requiring your own credentials

Generate your own signing keystore, create `key.properties`, add both to `.gitignore`, configure signing, update the app icon and splash screen, and archive obfuscation symbols for each release. Never share the keystore or passwords.
