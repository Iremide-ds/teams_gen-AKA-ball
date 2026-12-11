# ball

A Flutter app that builds balanced five-a-side teams from a pool of players.

Add players with a 1–5 rating, one or more positions and a mentality, choose who
is playing, and let the generator split them into evenly matched teams. You can
fine-tune the result by swapping players by hand, then share the teams as text.

## Features

- **Pool**: add, edit and browse players. Mark who is playing, or select
  everyone at once.
- **Generator**: create balanced teams from every player marked as playing.
- **Teams**: view the generated teams, swap players between them, and share the
  line-ups.
- **Credits**: the people behind the app.

## Getting started

### Requirements

- [FVM](https://fvm.app/). The project pins Flutter 3.50.0 in [.fvmrc](.fvmrc);
  run `fvm install` to get it.
- An Android emulator or device, or an iOS simulator or device (Xcode required
  for iOS)

### Install and run

```sh
fvm flutter pub get
fvm flutter run -t lib/main.dart          # live environment
fvm flutter run -t lib/main_sample.dart   # sample environment
```

VS Code users can pick a configuration from [.vscode/launch.json](.vscode/launch.json):
`ball (live)` or `ball (sample)`, each in debug, profile or release mode.

## Environments

| Environment | Entry point | Player data |
| --- | --- | --- |
| Live | `lib/main.dart` | Local Drift database on Android and iOS. The pool starts empty; use **Add** to create players. |
| Sample | `lib/main_sample.dart` | In-memory sample players. Changes are lost on restart and never touch the live database. |

Each entry point passes its `AppEnvironment` to `runBallApp`. App code reads
the current environment through `environmentProvider`, and
`playerPoolRepositoryProvider` uses it to choose the live or sample repository.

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
device and installed apps.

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
    shared/
      data/              Drift database and player pool repositories
      models/            Player, team, rating, position, mentality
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

See [CONTRIBUTING.md](CONTRIBUTING.md) for the full contribution workflow.
