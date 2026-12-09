# Trip Planner

A travel planner: browse countries from restcountries.com and keep your own
trips (dates, budget, notes, rating) on a CRUD backend. Lab 2, Mobile Development.

![Countries](docs/screenshot_countries.png) ![My trips](docs/screenshot_trips.png)

(Add two screenshots to `docs/` with these names.)

## Run

```
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define=COLLECTION_HOST=YOUR_ID.mockapi.io
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols/1.0.0 --dart-define-from-file=env/prod.json
```

Fake sign-in uses username `demo` and password `demo`. The fake mode does not require a network connection. More in [docs/SETUP.md](docs/SETUP.md).

## Architecture

- `lib/core/`: ApiClient (https, 10 s timeout, token from secure storage), sealed ApiException, shared Loading / Error / Empty views, Env.
- `lib/features/<name>/`: `data/` (model, repository interface, Http and Fake), `state/` (one ChangeNotifier), `ui/` (screens).
- Four features: auth, catalogue (public API + file cache), collection (CRUD), settings (prefs, photo, About).
- main.dart is the only composition root; `--dart-define=USE_FAKES=true` runs everything with no network.
- `tool/check_layers.sh` keeps `package:http` inside core/api and the repositories.

## Quality

- `flutter analyze`: paste the output here (0 issues).
- `dart format .`: paste the output here (no diff).
- Tests: run `flutter test` and write the count here (the suite has about 60).

## Team

| Area | Owner |
| --- | --- |
| Core and catalogue | Aiganym Bakyt |

## Decisions

The token is added only by ApiClient and is never sent to the public catalogue host (Aiganym Bakyt).
Exceptions are a sealed class, so a new failure cannot compile until every screen handles it (Aiganym Bakyt).
The catalogue is searched through the API's own region and name endpoints instead of fetching everything (Aiganym Bakyt).
The collection list is reloaded from the server after a save or delete, so it shows the server's answer (Aiganym Bakyt).
The last good catalogue list lives in the documents directory, because the temp directory can be cleared (Aiganym Bakyt).
Settings are read from shared_preferences before runApp, so the first frame has the right theme (Aiganym Bakyt).
Each notifier ignores answers that arrive after a newer request or after dispose, so leaving a screen mid-load is silent (Aiganym Bakyt).
Derived values such as nights and status live in the Trip model, not in build (Aiganym Bakyt).

## Pre-release checklist

Replace with the lecture's fourteen boxes if they differ; add the proof to each.

- [ ] flutter analyze: 0 issues
- [ ] dart format .: no diff
- [ ] flutter test: green, offline, under 10 s
- [ ] tool/check_layers.sh prints nothing
- [ ] no print(), no `catch (e) {}`
- [ ] version bumped in pubspec.yaml
- [ ] applicationId is mine (kz.kbtu.aiganymbakyt.lab02)
- [ ] key.properties and *.jks are not in git history
- [ ] release signed (docs/keytool_printcert.txt)
- [ ] built with --obfuscate --split-debug-info, symbols archived
- [ ] INTERNET and CAMERA declared; iOS usage string present
- [ ] icon, splash and app name are mine
- [ ] installed from the APK on a phone over mobile data
- [ ] About shows version, release, environment and host
