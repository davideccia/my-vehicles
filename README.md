<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="brand/kit/lockups/lockup-horizontal-white.svg">
    <img alt="My Vehicles" src="brand/kit/lockups/lockup-horizontal-ink.svg" width="480">
  </picture>
</p>

<p align="center">
  Track refuels, maintenance and service reminders for every vehicle you own.<br>
  A from-scratch Flutter rewrite of the Kotlin/Jetpack Compose Android app
  (<a href="https://github.com/davideccia/my-vehicles-an">my-vehicles-an</a>):
  same features, same stored data, every Flutter platform — mobile first.
</p>

> [!NOTE]
> Android and web are feature-complete. iOS and desktop have their platform
> setup in place but are not yet built or verified on a device.

<p align="center">
  <img src="screenshots/vehicles.png" alt="Vehicles list" width="19%">
  <img src="screenshots/refuels.png" alt="Refuels with tank gauge" width="19%">
  <img src="screenshots/services.png" alt="Services" width="19%">
  <img src="screenshots/reminders.png" alt="Service reminders, km and time based" width="19%">
  <img src="screenshots/reports.png" alt="Spending report" width="19%">
</p>

## Features

- **Vehicles** — brand, model, unique plate, year, fuel type, purchase date and
  odometer, colour; per-vehicle refuel/service counts and current odometer.
  Deletion is blocked while refuels, services or reminders reference a vehicle.
- **Refuels** — date, quantity, unit price and total (quantity auto-computed from
  price and total, overridable), place, odometer and tank status with a fill gauge.
- **Services** — custom service types with a searchable icon picker (65 icons),
  date, amount, place, notes and odometer.
- **Odometer guard** — a new refuel or service can't record an odometer below the
  vehicle's highest known reading (purchase, refuels, services).
- **Reminders** — per vehicle and service type, every N km, every N days/months/
  years, or both (due at whichever comes first), with progress, remaining/overdue
  distance and time, and an overdue warning.
- **Reports** — redesigned from scratch, not a port of the old screens.
- **Self-hosted backup & restore** — sync to your own backup agent on the LAN:
  connection test with schema-version check, remote dashboard stats, full backup
  and confirmed restore with step progress.
- **Settings** — Italian (default) and English switched at runtime, system/light/
  dark theme, demo data seeder, app version.

## Data compatibility

The SQLite layout mirrors the original Room schema v6 (table and column names,
enum wire values, dates as epoch-day integers), plus the reminder interval
columns; backup JSON uses the same snake_case rows with schema version `"7"`,
so it needs the backup agent ≥ 0.3.0. There is no in-place upgrade from
the Android app: install the Flutter app fresh and move your data with
**backup (Kotlin app) → restore (Flutter app)** through the backup agent.

## Tech stack

| Area | Choice |
|---|---|
| UI | Flutter + [`material_ui`](https://pub.dev/packages/material_ui) (Material 3), adaptive from phone to desktop/web |
| State | MVVM per the official Flutter architecture guide: `ChangeNotifier` ViewModels + `Command`/`Result` |
| DI | `provider` |
| Navigation | `go_router` with `StatefulShellRoute` (5 tabs) |
| Database | `drift` (SQLite), schema-compatible with Room v6 |
| Localization | `flutter_localizations` + `intl`, ARB files (Italian template, English) |
| Backup | `http` against the self-hosted agent |
| Settings | `shared_preferences` |
| Theming | Brand palette (no dynamic colour) + stored theme mode |
| Tests | `flutter_test` + `mocktail`, plus an architecture guard test |

## Architecture

Layered UI → domain → data, following the official Flutter architecture guide
(the `compass_app` sample). Views talk only to their ViewModel; ViewModels take
repositories by constructor and expose immutable state plus a `Command` per user
action; fallible operations return a `Result` matched exhaustively. Repositories
are the single source of truth per entity and expose streams; services wrap one
external thing each (database, backup HTTP client, settings store).

```
lib/
├── config/        # provider wiring (services, repositories, use cases)
├── data/
│   ├── repositories/
│   └── services/  # drift database + DAOs, backup client, settings store
├── domain/        # pure Dart: models, enums, odometer guard, formatters, use cases
├── routing/       # go_router setup and path constants
├── ui/            # per-feature views + ViewModels, core theme and widgets
└── utils/         # Command, Result
```

`lib/domain` and `lib/ui` stay free of `dart:io` so every platform keeps working;
`test/` mirrors `lib/`, and `test/architecture_test.dart` fails on any import that
breaks the layer or portability rules.

## Getting started

Prerequisites: the [Flutter SDK](https://docs.flutter.dev/get-started/install)
(Dart ^3.14) and the toolchain for your target platform.

```bash
flutter pub get
dart run build_runner build   # generate drift code after editing tables/DAOs
flutter run
```

Checks:

```bash
flutter analyze
flutter test                                   # all tests
flutter test test/path/to/file_test.dart       # one file
flutter test --name "substring of test name"   # one test
```

## Releases

`make release` bumps the version in `pubspec.yaml`, runs the checks and commits
`chore(release): X.Y.Z version`. Pushing that commit to `main` makes GitHub
Actions tag it `X.Y.Z`, create the release and attach the signed APK
(`.github/workflows/`). Signing uses the repository secrets
`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and
`ANDROID_KEY_PASSWORD`.

## Brand

[brand/README.md](brand/README.md): logo kit (M-tornante), palette, usage
guidelines.
