# Packages (R33)

Versions are the resolved ones in `pubspec.lock`, checked against pub.dev on
2026-12-09 (release date = published date of the resolved version; pub points
are the package's current pub.dev score out of 160).

| Package | Publisher | Pub points | Platforms | Transitive deps | Verdict |
| --- | --- | --- | --- | --- | --- |
| http 1.6.0 (2025-11-10) | dart.dev | 160 | Dart: Android, iOS, web, desktop | 4 (async, http_parser, meta, web) | Official Dart HTTP client; used only behind `ApiClient` and in `MockClient` tests, which is exactly the seam the architecture needs. |
| provider 6.1.5+1 (2025-08-19) | dash-overflow.net | 150 | Android, iOS, web, desktop | 3 (nested, collection, flutter) | Small, stable `ChangeNotifier` wiring (`watch`/`read`/`select`) with no extra architecture; points lost on documentation, not maintenance. |
| shared_preferences 2.5.6 (2026-10-05) | flutter.dev | 160 | Android, iOS, web, desktop | 7 platform packages | Official Flutter plugin for the two small app settings (theme, default region); the right store because `SettingsNotifier` reads it before `runApp`. |
| flutter_secure_storage 11.2.0 (2026-09-16) | steenbakker.dev | 160 | Android, iOS, macOS, Windows, Linux, web | 7 platform packages | The only place the auth token may live (R29); platform-backed (Keychain/Keystore) rather than a plain file. |
| path_provider 2.1.6 (2026-06-15) | flutter.dev | 160 | Android, iOS, desktop | 6 platform packages | Gives the documents directory for the offline catalogue cache (R30) and a documents-based path for the profile photo (never temp, R32). |
| url_launcher 6.3.3 (2026-10-02) | flutter.dev | 160 | Android, iOS, web, desktop | 8 platform packages | Opens the country detail's Wikipedia link with `launchUrl` and a checked `bool` (R27); official plugin, no custom intent code. |
| image_picker 1.2.4 (2026-10-06) | flutter.dev | 160 | Android, iOS, web, desktop | 8 platform packages | Captures the profile photo behind the permission flow (R31); official plugin with a `null` result on cancel. |
| permission_handler 13.1.1 (2026-12-07) | baseflow.com | 160 | Android, iOS, macOS, Windows, web | 7 platform packages | Reports granular camera-permission statuses including `permanentlyDenied`, which the settings screen turns into a dialog → `openAppSettings()` (R31); very fresh release, watch for regressions. |
| package_info_plus 10.2.2 (2026-10-01) | fluttercommunity.dev | 150 | Android, iOS, web, desktop | 10 (ffi, web, http, meta, …) | Reads the installed version/build for the About screen (R41); heavier transitive set than the feature needs, but it is the standard plugin for this. |

`pubspec.lock` is committed. Dev-only: `flutter_lints` 6.0.0 (analyzer rules,
R37) and `flutter_test` from the SDK.
