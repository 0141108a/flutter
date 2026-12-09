# Packages

| Package | Purpose | Platforms | Verdict |
| --- | --- | --- | --- |
| http | REST requests and MockClient tests | Android, iOS, web, desktop | Provides a testable HTTP client used only in the API layer and repositories. |
| provider | ChangeNotifier dependency injection | Android, iOS, web, desktop | Exposes app state through read, watch and select. |
| shared_preferences | Small app settings | Android, iOS, web, desktop | Stores theme and default region preferences. |
| flutter_secure_storage | Secure token storage | Android, iOS, web, desktop | Stores the sign-in token using platform secure storage. |
| path_provider | Application directories | Android, iOS, desktop | Locates the persistent documents directory for cache and profile photo. |
| url_launcher | External links | Android, iOS, web, desktop | Opens country and contact links through the operating system. |
| image_picker | Camera image capture | Android, iOS, web, desktop | Captures the profile photo. |
| permission_handler | Runtime camera permission | Android, iOS, web, desktop | Requests camera permission and handles denial states. |
| package_info_plus | App metadata | Android, iOS, web, desktop | Reads the installed app version and build number for About. |

Before submission, record the exact release date, pub.dev points, supported platforms and transitive dependencies for each package version resolved in `pubspec.lock`.
