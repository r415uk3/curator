# Packages

One sentence per package in `pubspec.yaml`. Checked on pub.dev on 2026-12-03; versions are the ones in `pubspec.lock`.

| Package | Version | Publisher | Released | Platforms | Points | Deps | Verdict |
|---|---|---|---|---|---|---|---|
| http | 1.6.0 | dart.dev | 2025-11-10 | all six | 160/160 | 4 | Keep: the Dart team's client, and `MockClient` from the same package is what the repository tests use. |
| provider | 6.1.5+1 | dash-overflow.net | 2025-08-19 | all six | 150/160 | 3 | Keep: the state management of the course; `watch`, `read`, `select` are all it is used for. |
| shared_preferences | 2.5.6 | flutter.dev | 2026-10-05 | all six | 160/160 | 7 | Keep: three small settings (dark mode, default type, photo path), read before `runApp`. |
| flutter_secure_storage | 11.2.0 | steenbakker.dev | 2026-09-16 | all six | 160/160 | 7 | Keep: the only place the token lives; not a Flutter-team package, so it is wrapped in `SecureStore` and can be replaced in one file. |
| path_provider | 2.1.6 | flutter.dev | 2026-06-15 | all but web | 160/160 | 6 | Keep: the documents folder for the collection cache and the profile photo; no web is fine, the app is Android and iOS. |
| image_picker | 1.2.4 | flutter.dev | 2026-10-06 | all six | 160/160 | 8 | Keep: camera and gallery for the profile photo. |
| permission_handler | 13.0.2 | baseflow.com | 2026-09-04 | android, ios, windows, web | 160/160 | 7 | Keep: the camera permission flow with all statuses; it forces `compileSdk = 37`. |
| url_launcher | 6.3.3 | flutter.dev | 2026-10-02 | all six | 160/160 | 8 | Keep: opens the museum page of an artwork from the detail screen. |
| package_info_plus | 10.2.2 | fluttercommunity.dev | 2026-10-01 | all six | 150/160 | 10 | Keep: version and build number on the About screen; the most dependencies of all, but nothing else gives the version at run time. |

Dev only (never in the release build):

| Package | Version | Publisher | Released | Points | Verdict |
|---|---|---|---|---|---|
| flutter_lints | 6.0.0 | flutter.dev | 2025-05-27 | 160/160 | Keep: the lint set behind `flutter analyze`. |
| shared_preferences_platform_interface | 2.4.2 | flutter.dev | 2026-03-25 | 150/160 | Keep: the in-memory preferences for tests. |
| flutter_launcher_icons | 0.14.4 | fluttercommunity.dev | 2025-06-10 | 150/160 | Keep: generates the adaptive icon from one PNG; run once per icon change. |
| flutter_native_splash | 2.4.8 | jonhanson.net | 2026-05-29 | 150/160 | Keep: generates the splash, Android 12 included; a single maintainer, but it only runs at build time. |
| integration_test | Flutter SDK | flutter.dev | with the SDK | n/a | Keep: one end-to-end run of the whole app on a device with the fakes. |
