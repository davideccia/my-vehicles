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
> **Work in progress.** The data layer, domain logic, ViewModels, localization and
> settings are done and tested; the UI, backup/restore, reports and release builds
> are being built phase by phase. See the [roadmap](docs/00-roadmap.md) for the
> build order and current status.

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
- **Reminders** — "every N km" per vehicle and service type, with progress,
  remaining/overdue kilometres and an overdue warning.
- **Reports** — redesigned from scratch (phase R of the roadmap), not a port of
  the old screens.
- **Self-hosted backup & restore** — sync to your own backup agent on the LAN:
  connection test with schema-version check, remote dashboard stats, full backup
  and confirmed restore with step progress.
- **Settings** — Italian (default) and English switched at runtime, system/light/
  dark theme, demo data seeder, app version.

## Data compatibility

The SQLite layout mirrors the original Room schema v6 exactly (table and column
names, enum wire values, dates as epoch-day integers), and backup JSON uses the
same snake_case rows and schema version `"6"`. There is no in-place upgrade from
the Android app: install the Flutter app fresh and move your data with
**backup (Kotlin app) → restore (Flutter app)** through the backup agent.
The full wire contract is in [docs/03-backup-settings-i18n.md](docs/03-backup-settings-i18n.md).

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
| Theming | `dynamic_color` + stored theme mode |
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

## Documentation

| Doc | Contents |
|---|---|
| [docs/00-roadmap.md](docs/00-roadmap.md) | Build order, open decisions, feature-parity checklist |
| [docs/01-data-layer.md](docs/01-data-layer.md) | Drift schema, DAO SQL, seeder |
| [docs/02-domain-logic.md](docs/02-domain-logic.md) | Validation, odometer rules, ViewModels |
| [docs/03-backup-settings-i18n.md](docs/03-backup-settings-i18n.md) | Backup API contract, settings, ARB conversion |
| [docs/04-ui.md](docs/04-ui.md) | Navigation, screens, dialogs |
| [docs/05-platform-build.md](docs/05-platform-build.md) | Platform config, signing, release |
| [brand/README.md](brand/README.md) | Logo kit (M-tornante), palette, usage guidelines |

The Kotlin app is the behaviour spec: where its docs disagree with its code, the
code wins. Architecture, naming and visual design follow Flutter best practices
and the design system defined in roadmap Step 4.0, not the Kotlin source.

## Roadmap status

| Phase | Scope | Status |
|---|---|---|
| 0–1 | Foundations, data layer (drift tables, DAOs, repositories, seeder) | Done |
| 2 | Domain logic, validators, ViewModels, DI wiring | Done |
| 3 | Localization (it/en), settings store, locale + theme wiring | Done |
| 4 | Design system, theme, shared components, screens and dialogs | Next |
| 5 | Backup/restore client and end-to-end tests | Planned |
| R | Reports, redesigned from scratch | Planned |
| 6 | Platform builds and release — Android first, then iOS, desktop, web | Planned |
