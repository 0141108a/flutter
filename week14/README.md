# Users App

A Flutter application for viewing and managing users.

## Features
- User authentication
- Users list and user details
- Create users
- Offline cache
- Dark mode
- City filter
- Profile photo
- Environment configuration
- Debug API host switch
- App icon and splash screen

## Environments

Default:
```powershell
flutter run
```

Fake users:
```powershell
flutter run --dart-define=USE_FAKES=true
```

Local:
```powershell
flutter run --dart-define-from-file=env/local.json
```

Production:
```powershell
flutter run --dart-define-from-file=env/prod.json
```

## Release

Build APK:
```powershell
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Build App Bundle:
```powershell
flutter build appbundle --release --dart-define-from-file=env/prod