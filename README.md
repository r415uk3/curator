# Curator — hang your own exhibition

A Flutter app that searches the open collection of the Cleveland Museum of Art and lets you build an exhibition from it: each work gets a room, a place on the wall, a wall label and an install day. It is for anyone who has walked through a museum thinking "I would have hung this next to that".

| <img src="docs/collection.png" width="240" alt="The museum's collection: a search for thinker filtered to sculpture"> | <img src="docs/exhibition.png" width="240" alt="My exhibition: works in the order of the walk, with their status"> | <img src="docs/form.png" width="240" alt="The form: title, artist, room, place, install day, wall label"> |
|---|---|---|
| The museum's collection: search and type go to the API | My exhibition, in the order a visitor walks it | Adding a work from the collection |

## Run it

```
flutter pub get
flutter run --dart-define=USE_FAKES=true        # no network needed
flutter run --dart-define-from-file=env/prod.json
```

With the fakes, sign in with any email and any password of eight characters. The password `password` is refused on purpose, to show the error from the server.

Release APK (arm64): [Releases](https://github.com/r415uk3/curator/releases).

## Architecture (five lines)

- `lib/features/<name>/`: screens, one ChangeNotifier, the repository interface with its `Http…` and `Fake…` classes; `artworks` is the catalogue, `exhibition` is the collection, `account` is sign-in, settings and about, `home` is the app shell.
- `lib/core/api/`: `ApiClient` (`Uri.https`, one 10 s timeout, status checks) and the sealed `ApiException` with six subclasses.
- `lib/core/storage/` and `lib/core/widgets/`: the secure store for the token; the loading, error, empty and offline views both lists share.
- `lib/main.dart` is the composition root: the only file that names an `Http…` class, and `USE_FAKES=true` swaps both repositories.
- `flutter test`: 55 tests, offline, in about three seconds: models, both repositories against a `MockClient`, every ChangeNotifier, one widget test per list and one for the form.

## The two APIs

| | Catalogue | Collection |
|---|---|---|
| What | artworks | placements: title, artist, room, place, install day, wall label, hung, artwork id, picture |
| Where | `openaccess-api.clevelandart.org`, the Cleveland Museum of Art Open Access API, public and read-only | `6b13d1c5fcefbeb981f40dac.mockapi.io`, a MockAPI.io project |
| Calls | `GET /api/artworks/?q=&type=`, `GET /api/artworks/{id}` | GET, POST, PUT, DELETE on `/placements` |

The search text and the type chip both go to the API as query parameters; nothing is filtered on the phone.

### Both APIs in Postman

| Request | Answer |
|---|---|
| `GET /api/artworks/?q=thinker&type=Sculpture&has_image=1&limit=5` on the museum API | [200, three sculptures](docs/postman_artworks_get.png) |
| `POST /api/v1/placements` with a JSON body | [201, the placement with the id the server gave](docs/postman_placements_post.png) |
| `GET /api/v1/placements` | [200, the list with that placement](docs/postman_placements_get.png) |

<img src="docs/postman_placements_post.png" width="720" alt="Postman: POST to placements answers 201 Created with the saved placement">

## Quality

```
$ flutter analyze
Analyzing curator...
No issues found!

$ dart format .
Formatted 72 files (0 changed)

$ flutter test
00:03 +55: All tests passed!

$ ./tool/check_layers.sh
(no output)
```

`flutter test integration_test --dart-define=USE_FAKES=true` runs the whole app once on a device: sign in, open an artwork, see the offered free place, try a taken one, add it at a free one, see it in the exhibition.

## Pre-release checklist

- [x] 1. `applicationId` is mine, not `com.example`: `kz.yergali.curator` (`android/app/build.gradle.kts`)
- [x] 2. `minSdk` / `targetSdk` / `versionCode` / `versionName` come from `flutter.*` (`build.gradle.kts`)
- [x] 3. Version bumped, build number went up: `1.0.0+1` → `1.0.1+2` (`pubspec.yaml`, `CHANGELOG.md`)
- [x] 4. Keys are ignored and were never committed: `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing
- [x] 5. Release is signed with my upload key, not the debug key: `docs/signing.txt`
- [x] 6. The keystore is backed up somewhere that is not this laptop: Google Drive
- [x] 7. Hosts and environment are set at build time: `env/prod.json`; `grep -rn fromEnvironment lib/` prints only `core/env.dart`
- [x] 8. Developer switches are behind `kDebugMode`: there are none; the request log in `ApiClient` is
- [x] 9. My icon, adaptive on Android: `mipmap-anydpi-v26/ic_launcher.xml`
- [x] 10. My splash, Android 12 included: `values-v31/styles.xml`
- [x] 11. Display name is "Curator": `android:label`, `CFBundleDisplayName`
- [x] 12. INTERNET is in the main manifest: `aapt2 dump badging` shows `android.permission.INTERNET`
- [x] 13. Built with `--obfuscate --split-debug-info`, symbols archived with the APK: `releases/<version>/`
- [x] 14. Installed from the file on a real phone over mobile data, and published as a GitHub Release: `curator-1.0.1-arm64.apk` from the [v1.0.1 Release](https://github.com/r415uk3/curator/releases/tag/v1.0.1)

## Decisions

1. Two `ApiClient` objects, one per host; only the exhibition client gets the secure store, so the token never goes to the museum. (Yergali Ussibaliyev)
2. Every `fromJson` reads fields through `readField<T>`, so a wrong type names its field and becomes `BadResponseException` in the repository. (Yergali Ussibaliyev)
3. Each repository is an interface with an `Http…` and a `Fake…` class, and the screens were built against the fakes first. (Yergali Ussibaliyev)
4. Errors are one sealed class; the shared `ErrorView` switches on it without a `default`, so a new subclass does not compile until it has a message. (Yergali Ussibaliyev)
5. A placement leaves the list only after the server confirmed the delete; a failed delete shows a message and keeps it. (Yergali Ussibaliyev)
6. "One work per place in a room" is a method on `ExhibitionModel` with a test; the form asks the model, it does not decide, and the place it offers comes from `firstFreePlace` on the same model. (Yergali Ussibaliyev)
7. `ExhibitionModel.sorted` returns a new list by room and place; the server order in `items` is never changed in place. (Yergali Ussibaliyev)
8. A late answer to an old search is dropped by a request number in `ArtworksModel`; the detail screen checks `mounted` after its request. (Yergali Ussibaliyev)
9. The collection cache is one file in the documents folder; the offline banner shows only when the list came from it. (Yergali Ussibaliyev)
10. The sign-in is fake and the README says so; the token is still stored in secure storage and sent as a Bearer header like a real one. (Yergali Ussibaliyev)
11. The museum is Cleveland, not Chicago: the Art Institute's image server refuses non-browser clients, Cleveland's pictures load directly. (Yergali Ussibaliyev)

## Credits

Artwork data and images: the Cleveland Museum of Art Open Access programme (CC0).

## Team

Solo, with the instructor's permission. Owners, workflow and backend are in [`TEAM.md`](TEAM.md).
