# Trip Planner

A travel planner: browse countries from the public countries.dev API
(REST Countries-compatible; restcountries.com v3.1 was deprecated by its
provider) and keep your own trips (dates, budget, notes, rating) on a CRUD
backend. Lab 2, Mobile Development. Individual submission (see TEAM.md).

![Countries](docs/screenshot_countries.png) ![My trips](docs/screenshot_trips.png)

Screenshots from the signed release build on the Pixel_7 emulator:
`docs/screenshot_countries.png` (real catalogue data, release mode),
`docs/screenshot_trips.png` (fake repositories, `USE_FAKES=true`),
plus `docs/screenshot_about.png`.

## Run

```
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define=COLLECTION_HOST=YOUR_ID.mockapi.io
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols/1.0.1 --dart-define-from-file=env/prod.json
```

Fake sign-in uses username `demo` and password `demo`. The fake mode does not require a network connection. Real sign-in uses the DummyJSON test account shown on the login screen. The collection backend host in `env/prod.json` is still a placeholder (`YOUR_ID.mockapi.io`) — create the MockAPI `trips` resource and replace it (see TEAM.md); until then real-mode trips shows the error state with Retry. More in [docs/SETUP.md](docs/SETUP.md).

## Architecture

- `lib/core/`: ApiClient (https, 10 s timeout, token from secure storage), sealed ApiException, shared Loading / Error / Empty views, Env.
- `lib/features/<name>/`: `data/` (model, repository interface, Http and Fake), `state/` (one ChangeNotifier), `ui/` (screens).
- Four features: auth, catalogue (public API + file cache), collection (CRUD), settings (prefs, photo, About).
- main.dart is the only composition root; `--dart-define=USE_FAKES=true` runs everything with no network.
- `tool/check_layers.sh` keeps `package:http` inside core/api and the repositories.

## Quality

Run on 2026-12-09 (Flutter 3.47.7, Dart 3.13.5):

```
$ flutter analyze
No issues found!

$ dart format --output=none --set-exit-if-changed .
Formatted 59 files (0 changed)

$ flutter test
00:05 +61: All tests passed!

$ bash tool/check_layers.sh
(no output — `package:http` stays in core/api and the repositories)
```

## Team

Individual submission — one owner for everything (see TEAM.md):

| Area | Owner |
| --- | --- |
| core/api, core/storage, auth, catalogue | Aiganym Bakyt |
| collection, settings, tests, release | Aiganym Bakyt |

## Decisions

The token is added only by ApiClient and is never sent to the public catalogue host (Aiganym Bakyt).
Exceptions are a sealed class, so a new failure cannot compile until every screen handles it (Aiganym Bakyt).
The catalogue is searched through the API's own region and name endpoints instead of fetching everything (Aiganym Bakyt).
The collection list is reloaded from the server after a save or delete, so it shows the server's answer (Aiganym Bakyt).
The last good catalogue list lives in the documents directory, because the temp directory can be cleared (Aiganym Bakyt).
Settings are read from shared_preferences before runApp, so the first frame has the right theme (Aiganym Bakyt).
Each notifier ignores answers that arrive after a newer request or after dispose, so leaving a screen mid-load is silent (Aiganym Bakyt).
Derived values such as nights and status live in the Trip model, not in build (Aiganym Bakyt).
The catalogue host moved from restcountries.com v3.1 to countries.dev after the provider deprecated v3.1, and the record-shape mapping lives inside the HTTP repository so the Country model and cache format did not change (Aiganym Bakyt).
Retry and pull-to-refresh repeat the last requested region, stored on the notifier, instead of recomputing one from settings (Aiganym Bakyt).

## Pre-release checklist

Verified 2026-12-09; proof in parentheses. One honest exception is the
physical-phone box, noted inline.

- [x] flutter analyze: 0 issues ("No issues found!" above)
- [x] dart format .: no diff ("59 files (0 changed)" above)
- [x] flutter test: 61 green, offline (fakes/MockClient), ~5 s ("+61: All tests passed!")
- [x] tool/check_layers.sh prints nothing (run 2026-12-09, empty output)
- [x] no print(), no `catch (e) {}` (grep over lib/; only `log(name: 'api')` in debug)
- [x] version bumped in pubspec.yaml (1.0.1+2)
- [x] applicationId is mine (kz.kbtu.aiganymbakyt.lab02 in build.gradle.kts)
- [x] key.properties and *.jks are not in git history (gitignored; verified with `git log --all --name-only`)
- [x] release signed with the upload keystore (docs/keytool_printcert.txt; `apksigner verify` SHA-256 8e24a7a3…b481)
- [x] built with --obfuscate --split-debug-info, symbols archived (`build/symbols/1.0.1/`)
- [x] INTERNET and CAMERA declared in the main manifest; iOS camera/photo usage strings present
- [x] icon (adaptive vector), Android 12 splash and app name "Trip Planner" are mine
- [x] installed from the signed release APK and verified on the Pixel_7 emulator (countries, trips in fake mode, settings, About all walked; **no physical phone was available, so the real-phone-over-mobile-data check still has to be done on a device**)
- [x] About shows version, release, environment and host (docs/screenshot_about.png: 1.0.1, release, prod, host)
