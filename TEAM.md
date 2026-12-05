# Team

Lab 2 is done solo, with the instructor's permission. There is one owner for everything and no second reviewer, so this file says what replaces the review.

## Owners

| Area | Owner |
|---|---|
| `lib/core/api`, `lib/core/storage`, `lib/core/widgets` | Yergali Ussibaliyev |
| `lib/features/artworks` (the catalogue) | Yergali Ussibaliyev |
| `lib/features/exhibition` (the collection) | Yergali Ussibaliyev |
| `lib/features/account`, `lib/features/home` | Yergali Ussibaliyev |
| `test/`, `integration_test/` | Yergali Ussibaliyev |
| Release (signing, icon, splash, GitHub Releases) | Yergali Ussibaliyev |

## Backend

| Resource | Where it comes from | Base URL |
|---|---|---|
| Artworks (catalogue, read-only) | Cleveland Museum of Art Open Access API, public, no key | `https://openaccess-api.clevelandart.org/api/artworks` |
| Placements (collection, CRUD) | MockAPI.io, a hosted mock service | `https://6b13d1c5fcefbeb981f40dac.mockapi.io/api/v1/placements` |

The hosts come from `--dart-define` (`ART_HOST`, `EXHIBIT_HOST`, `EXHIBIT_PATH`), see `env/prod.json`.

## Workflow

- The first version (v1.0.0) was built on `main`. Since then a change goes on a `feature/<name>` branch and is merged into `main` through a pull request (see #1); a one-line documentation fix may go straight to `main`.
- With no second person, the review is the checks, run before every merge: `flutter analyze`, `dart format .`, `flutter test`, `tool/check_layers.sh`.
- Commit messages name the change.

## Contributions

```
$ git shortlog -sn        (5 December 2026)
    21	yergali07
     1	Yergali Ussibaliyev
```

Both lines are the same person: `yergali07` is the name in the local git config, `Yergali Ussibaliyev` is the merge commit GitHub made for pull request #1.

## Decisions

Each one was made by Yergali Ussibaliyev.

1. Two `ApiClient` objects, one per host. Only the exhibition client gets the secure store, so the token is never sent to the museum.
2. `readField<T>` instead of `as` in every `fromJson`: a wrong type names its field in the error.
3. Each repository is an interface with an `Http…` and a `Fake…` class; `main.dart` is the only file that names an `Http…` class.
4. A placement leaves the list only after the server said yes; a failed delete leaves it where it was.
5. The rule "one work per place in a room" lives in `ExhibitionModel.isTaken`, with a test, and the form only asks it.
6. `ExhibitionModel.sorted` returns a new list in the order of the walk (room, then place); the order the server sent is kept in `items`.
7. A search answer that arrives after a newer search is ignored by a request number in `ArtworksModel`.
8. The status of a placement (hung, today, upcoming, overdue) is a getter on `Placement`, not computed in `build`.
9. The sign-in is fake and says so: there is no auth server in this lab, but the token is stored and sent like a real one.
10. The catalogue was first planned on the Art Institute of Chicago API; its image server refuses non-browser clients, so the app uses the Cleveland Museum of Art, whose pictures load directly.
