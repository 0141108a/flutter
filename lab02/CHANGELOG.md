# Changelog

## [1.0.1] - 2026-12-09

### Fixed
- Catalogue: migrated from restcountries.com v3.1 (deprecated by the
  provider; returns an error payload) to the keyless countries.dev API,
  with the record-shape mapping kept in `HttpCatalogueRepository`.
- Catalogue retry/refresh now repeats the last requested region instead of
  silently switching to the settings default (found by a failing 503
  widget test).
- Replaced the stock `MyApp` counter widget test with a real sign-in ->
  catalogue smoke test; suite is green again (61 tests).

### Added
- Signed release configuration (`android/key.properties`, gitignored),
  custom adaptive icon, Android 12 splash, "Trip Planner" app name,
  INTERNET + CAMERA in the main manifest, iOS camera/photo usage strings.
- Release APKs built with `--release --split-per-abi --obfuscate
  --split-debug-info` (symbols under `build/symbols/1.0.1/`), installed and
  verified on the Pixel_7 emulator; screenshots in `docs/`.

## [1.0.0] - 2026-12-09

### Added
- Countries catalogue (search, region filter, offline cache) and country detail.
- My trips: create, edit and delete against the CRUD backend.
- Sign-in with a token in secure storage, settings, profile photo, About screen.
