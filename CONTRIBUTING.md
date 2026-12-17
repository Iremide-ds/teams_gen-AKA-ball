# Contributing to ball

Thanks for helping improve ball. This guide covers how to set up the project,
the conventions the code follows, and what to check before you submit a change.

Everyone taking part is expected to follow the
[code of conduct](CODE_OF_CONDUCT.md).

## Setup

1. Install [FVM](https://fvm.app/), then install the Flutter version pinned in
   [.fvmrc](.fvmrc) (currently 3.50.0):

   ```sh
   fvm install
   ```
2. Fetch dependencies:

   ```sh
   fvm flutter pub get
   ```

3. Run the app. The sample environment is the quickest way to try a change,
   because it starts with players and never touches the on-device database:

   ```sh
   fvm flutter run -t lib/main_sample.dart
   ```

   Use `lib/main.dart` to test against the live Drift database.

Always run Flutter and Dart through `fvm` so everyone builds with the same SDK.
To upgrade Flutter, run `fvm use <version>`, which updates `.fvmrc`, and
commit the change.

## Project layout

Code lives under `lib/src/`, split into layers:

- `app/`: the root widget and bootstrap.
- `core/`: app-wide concerns such as the environment, routing, theme,
  logging and notifications.
- `features/<feature>/`: one folder per feature (`home`, `player_pool`,
  `team_generator`, `teams`, `match_history`), each split into:
  - `domain/`: models and use cases with no Flutter UI code.
  - `presentation/`: `pages/`, `widgets/` and `view_models/`.
- `shared/`: data, models, state and widgets used by more than one feature.

Put new code in the feature that owns it. Move it to `shared/` only once a
second feature needs it.

## Code conventions

- **Lints**: the project uses `flutter_lints`. `fvm flutter analyze` must
  report no issues.
- **Formatting**: run `fvm dart format .` before committing.
- **Imports**: use package imports (`package:ball/...`), not relative imports.
- **State**: use Riverpod providers and controllers. Read the environment
  through `environmentProvider`; don't branch on entry points elsewhere.
- **Data access**: go through `PlayerPoolRepository` for players and
  `MatchHistoryRepository` for recorded matches. Any change to an interface
  needs matching changes in both its live and sample implementations.
- **Navigation**: add pages as `AppRoute` subclasses in
  [routes.dart](lib/src/core/router/routes.dart) and register them in
  `appRoutes`.
- **Styling**: use the theme tokens in `core/theme/` (`AppColors`,
  `AppSpacing`, `AppRadius`, `AppFontSize`, and so on) instead of literal
  colors and sizes.
- **Magic numbers**: give them a named constant with a short comment saying
  what they mean, as in `GenerateBalancedTeams`.
- **Docs**: add a `///` comment to public classes and methods whose purpose or
  error behavior isn't obvious from the name, including what they throw.

## Database changes

Player data is stored with [Drift](https://drift.simonbinder.eu/) in
[app_database.dart](lib/src/shared/data/app_database.dart). Live users already
have data on their devices, so schema changes must never lose it.

When you change a table:

1. Update the table definition.
2. Increase `schemaVersion`, using a named constant for the new version.
3. Handle the upgrade from the previous version in `onUpgrade`.
4. Regenerate the bindings:

   ```sh
   fvm dart run build_runner build
   ```

5. Commit the regenerated `app_database.g.dart` with your change.
6. Add or update tests in
   [live_player_pool_repository_test.dart](test/src/shared/data/live_player_pool_repository_test.dart)
   or
   [live_match_history_repository_test.dart](test/src/shared/data/live_match_history_repository_test.dart).
7. Confirm existing rows still load. For example, players saved before
   positions existed must keep working with an empty position list.

## Team generation changes

The balancing algorithm lives in
[generate_balanced_teams.dart](lib/src/features/team_generator/domain/use_cases/generate_balanced_teams.dart).
It must keep these guarantees:

- Every playing player is assigned to a team.
- Team sizes differ by at most one.
- Invalid settings, or too few playing players, throw an `ArgumentError`.

Pass a seeded `Random` in tests so results are deterministic, and cover any
new behavior in
[generate_balanced_teams_test.dart](test/src/features/team_generator/domain/use_cases/generate_balanced_teams_test.dart).

## Tests

```sh
fvm flutter test
```

- Mirror the `lib/` path for new test files, for example
  `lib/src/shared/state/foo.dart` → `test/src/shared/state/foo_test.dart`.
- Override providers in a `ProviderScope` rather than relying on real storage.
  Use an in-memory database (`NativeDatabase.memory()`) or a fake repository.
  Widget tests that pump `BallApp` should override both
  `playerPoolRepositoryProvider` and `matchHistoryRepositoryProvider`.
- Add a test for every bug fix that fails without the fix.

## Before you submit

Check each of these:

- [ ] `fvm dart format .` leaves no changes
- [ ] `fvm flutter analyze` reports no issues
- [ ] `fvm flutter test` passes
- [ ] The change works in both the live and sample environments
- [ ] Drift bindings are regenerated and a migration is added, if the schema
      changed
- [ ] [README.md](README.md) is updated, if user-facing behavior changed

## Submitting a change

Day-to-day work happens on `develop`; `main` holds what has been released.

1. Fork the repository, or create a branch if you have write access, from
   `develop`. Name it after the change, for example
   `feature/goalkeeper-balancing` or `fix/swap-crash`.
2. Open a pull request into `develop`. The pull request template lists what to
   include and the checks above.
3. CI must pass before the change is merged.

- Keep each change focused on one thing.
- Write commit messages in the imperative mood, with a short summary line, for
  example `Add goalkeeper balancing to team generator`.
- In the description, explain what changed and why, how you tested it, and
  include screenshots for UI changes.

By contributing, you agree that your contributions are licensed under the
[MIT License](LICENSE).

## Releasing

Releases are built by GitHub Actions; see the "CI and releases" section of the
[README](README.md).

1. Bump `version:` in [pubspec.yaml](pubspec.yaml) (the part before `+`; CI sets
   the build number) on `develop`, then merge `develop` into `main`.
2. Tag the commit and push the tag:

   ```sh
   git checkout main && git pull
   git tag v1.1.0
   git push origin v1.1.0
   ```

3. The **Release Android** workflow publishes a GitHub release with the signed
   APK. Edit the generated notes if needed. Pushing to `main` also deploys the
   web app.

### Signing key

Release APKs are signed with the upload keystore stored in the repository
secrets `ANDROID_KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS` and
`KEY_PASSWORD`. Android only installs an update if it is signed with the same
key as the installed app, so **never lose or replace this keystore**. Keep a
backup outside the repository.

To create it (once):

```sh
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
base64 -i upload-keystore.jks | pbcopy   # paste into ANDROID_KEYSTORE_BASE64
```

To build a signed release locally, put the keystore in `android/app/` and
create `android/key.properties` (both are git-ignored):

```properties
storeFile=upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Without `key.properties`, release builds fall back to the debug key.

## Reporting bugs and suggesting features

[Open an issue](https://github.com/Iremide-ds/teams_gen-AKA-ball/issues/new/choose)
and pick the **Bug report** or **Feature request** template. For bugs, include
the steps to reproduce it, what you expected and what happened instead, the
app version, and the device and OS or browser. If you built the app yourself,
also give the environment (live or sample) and the output of
`fvm flutter --version`.

For a larger change, open a feature request first so the approach can be
agreed before you write the code.

Don't report security problems in public issues; follow
[SECURITY.md](SECURITY.md) instead.
