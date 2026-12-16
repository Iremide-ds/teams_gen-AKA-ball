# ball

[![CI](https://github.com/Iremide-ds/teams_gen-AKA-ball/actions/workflows/ci.yml/badge.svg?branch=develop)](https://github.com/Iremide-ds/teams_gen-AKA-ball/actions/workflows/ci.yml)

A Flutter app that builds balanced five-a-side teams from a pool of players.

Add players with a 1–5 rating, one or more positions and a mentality, choose who
is playing, and let the generator split them into evenly matched teams. You can
fine-tune the result by swapping players by hand, then share the teams as text.

## Features

- **Pool**: add, edit and browse players. Mark who is playing, or select
  everyone at once.
- **Generator**: create balanced teams from every player marked as playing.
- **Teams**: view the generated teams, swap players between them, share the
  line-ups, and record the final score.
- **History**: browse recorded matches, see each player's wins, draws, losses,
  streak and attendance, and apply rating changes suggested by their results.
- **Credits**: the people behind the app.

## Getting started

### Requirements

- [FVM](https://fvm.app/). The project pins Flutter 3.50.0 in [.fvmrc](.fvmrc);
  run `fvm install` to get it.
- An Android emulator or device, an iOS simulator or device (Xcode required
  for iOS), or Chrome for the web

### Install and run

```sh
fvm flutter pub get
fvm flutter run -t lib/main.dart          # live environment
fvm flutter run -t lib/main_sample.dart   # sample environment
fvm flutter run -d chrome -t lib/main.dart  # web
fvm flutter build web -t lib/main.dart    # web release build in build/web
```

VS Code users can pick a configuration from [.vscode/launch.json](.vscode/launch.json):
`ball (live)` or `ball (sample)`, each in debug, profile or release mode, or
`ball (live, web)` and `ball (sample, web)` to run in Chrome.

## Environments

| Environment | Entry point | Player data |
| --- | --- | --- |
| Live | `lib/main.dart` | Local Drift database: SQLite on Android and iOS, IndexedDB or OPFS in the browser. The pool and match history start empty; use **Add** to create players. |
| Sample | `lib/main_sample.dart` | In-memory sample players and four weekly sample matches. Changes are lost on restart and never touch the live database. |

Each entry point passes its `AppEnvironment` to `runBallApp`. App code reads
the current environment through `environmentProvider`, and
`playerPoolRepositoryProvider` and `matchHistoryRepositoryProvider` use it to
choose the live or sample repositories.

## How it works

### Players

Every player has a name, a rating from 1 to 5, a mentality, and one or more
positions (goalkeeper, defender, midfielder, winger, striker). New players must
have at least one position.

Players saved before positions were introduced stay in the database with an
unspecified position until they are edited; pick at least one position when
saving their changes. To edit a player, open them in the pool and select
**Edit player**.

### Team generation

The generator includes every playing player. The players-per-team setting is a
minimum: extra players are distributed so team sizes differ by at most one.

Each player's strength is their rating plus a small adjustment for their
mentality (for example, +0.3 for a winner, −0.3 for a blamer). The generator
then makes several randomized attempts, assigning players greedily and
improving each attempt with pairwise swaps, and keeps the attempt whose team
strengths are closest together. See
[generate_balanced_teams.dart](lib/src/features/team_generator/domain/use_cases/generate_balanced_teams.dart).

### Manual swaps

Tap a player, then a player on another team, to swap them. Tap the selected
player again to cancel. A manual swap may make the teams less balanced.

### Sharing

Use **Share teams** in the Generator or Teams tab to share the roster as text
through the apps available on the device. Supported destinations depend on the
device and installed apps. On the web, browsers that support the Web Share API
open the system share sheet; others copy the teams to the clipboard.

### Match history

After a game, open the Teams tab and select **Record result**. Enter each
team's score and, if the game was not today, its date. Teams can play several
matches on one matchday, but a match is always between two teams: with three
or more teams, choose the two that played and record each match of the
rotation in turn. The dialog keeps the date of
the last match saved, so a past matchday only needs picking once. The line-ups
are saved with each player's name and rating at the time, so later edits don't
rewrite history. The History tab lists matches under their matchday; delete a
mistaken result there.

The team with the higher score wins and the other loses; level scores are a
draw. For each player the History tab shows:

- **Record**: matches played, wins, draws, losses and win rate.
- **Streak**: the run of identical results in their latest matches, such as
  `W3`.
- **Attendance**: matchdays attended out of those recorded since their first
  one, so new players aren't counted absent from games before they joined, and
  sitting out one match of a rotation doesn't count as missing the day.

### Suggested ratings

Ratings start as a judgement call; results can refine them. Before each match,
every team's chance against each opponent is predicted from the gap between
their average ratings, Elo-style. A player gains 0.2 × (actual − predicted)
rating points per match, so an upset win earns the most and a draw between
even teams earns nothing. Once a player has played at least three matches at
their current rating, those points are added to the rating and rounded. If the
result differs, the History tab suggests it, and **Apply** saves it.

Only matches played at the current rating count, so after you apply a
suggestion the player starts afresh at the new rating. See
[suggest_player_ratings.dart](lib/src/features/match_history/domain/use_cases/suggest_player_ratings.dart).

## Project structure

```
lib/
  main.dart              Live entry point
  main_sample.dart       Sample entry point
  src/
    app/                 App widget and bootstrap
    core/                Environment, routing, theme, services, app-wide state
    features/
      home/              Home shell, bottom navigation, credits
      player_pool/       Player list, player form, details sheet
      team_generator/    Generator screen and balancing algorithm
      teams/             Generated teams view
      match_history/     History tab, player stats and rating suggestions
    shared/
      data/              Drift database, player pool and match history repositories
      models/            Player, team, match, rating, position, mentality
      state/             Shared Riverpod controllers
      widgets/           Reusable widgets
test/                    Unit and widget tests, mirroring lib/
```

Main packages: [hooks_riverpod](https://pub.dev/packages/hooks_riverpod) for
state, [go_router](https://pub.dev/packages/go_router) for navigation,
[drift](https://pub.dev/packages/drift) for storage and
[share_plus](https://pub.dev/packages/share_plus) for sharing.

## Development

```sh
fvm flutter analyze                       # lint
fvm flutter test                          # run all tests
fvm dart run build_runner build           # regenerate Drift bindings
```

After changing the database schema, regenerate the Drift bindings and add a
migration in [app_database.dart](lib/src/shared/data/app_database.dart):
bump `schemaVersion` and handle the upgrade in `onUpgrade`.

### Web

On the web, Drift runs SQLite from [web/sqlite3.wasm](web/sqlite3.wasm) in the
worker [web/drift_worker.js](web/drift_worker.js). Both must match the resolved
package versions in `pubspec.lock`. After upgrading `drift` or `sqlite3`,
replace them:

- `drift_worker.js`: copy it from the `drift` package in your pub cache
  (`~/.pub-cache/hosted/pub.dev/drift-<version>/drift_worker.js`).
- `sqlite3.wasm`: download it from the `sqlite3-<version>` release at
  <https://github.com/simolus3/sqlite3.dart/releases>.

The browser picks the storage backend. Serving the app with the
`Cross-Origin-Opener-Policy: same-origin` and
`Cross-Origin-Embedder-Policy: credentialless` (or `require-corp`) headers
enables the faster OPFS storage; without them the app uses IndexedDB.
[firebase.json](firebase.json) sets these on Firebase Hosting. Build with
`--no-web-resources-cdn` so CanvasKit is served from the same origin.

### App icon

The icon sources are in [assets/icon/](assets/icon/): `app_icon.png` (iOS,
Android legacy and web) and `app_icon_foreground.png` (the Android adaptive
icon, drawn on `#005128`). `generate_icon.py` writes the SVGs these PNGs were
rendered from (1024×1024, transparent background):

```sh
python3 assets/icon/generate_icon.py assets/icon/app_icon.svg full
python3 assets/icon/generate_icon.py assets/icon/app_icon_foreground.svg fg
```

After replacing the PNGs, regenerate every platform's icons:

```sh
fvm dart run flutter_launcher_icons
```

The generator also changes `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`
in `ios/Runner.xcodeproj/project.pbxproj`; revert that change.

## CI and releases

GitHub Actions workflows live in [.github/workflows/](.github/workflows/):

- **CI** ([ci.yml](.github/workflows/ci.yml)): on every push and pull request
  to `develop` or `main`, checks formatting, runs the analyzer, checks that the
  generated Drift bindings are up to date, runs the tests, and builds the web
  app and a debug APK.
- **Release Android** ([release-android.yml](.github/workflows/release-android.yml)):
  pushing a `v*` tag builds a signed universal APK and an app bundle, and
  attaches the APK to a GitHub release. Tags with a `-` (for example `v1.1.0-rc1`) are
  marked as pre-releases.
- **Deploy web** ([deploy-web.yml](.github/workflows/deploy-web.yml)): deploys
  `main` to Firebase Hosting, and each pull request into `main` to a preview
  channel that expires after 7 days. The Firebase project is set in
  [.firebaserc](.firebaserc); the deploy step is skipped until the
  `FIREBASE_SERVICE_ACCOUNT` secret is set.

### Installing the Android app

Download `app-release.apk` from the
[latest release](https://github.com/Iremide-ds/teams_gen-AKA-ball/releases/latest);
it runs on every Android device the app supports. To get updates
automatically, add the repository to [Obtainium](https://obtainium.imranr.dev/).

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for the full
workflow, including how to cut a release, and follow the
[code of conduct](CODE_OF_CONDUCT.md). Report bugs and suggest features through
the [issue templates](https://github.com/Iremide-ds/teams_gen-AKA-ball/issues/new/choose);
report security problems privately as described in [SECURITY.md](SECURITY.md).

## License

ball is released under the [MIT License](LICENSE).
