# AGENTS.md

My Vehicles: a vehicle maintenance tracker (vehicles, refuels, services, service types, km and time-based reminders, reports, settings with self-hosted backup/restore). The app's own code and tests are the behaviour spec.

## Status

The app is feature-complete for Android and web. iOS and desktop (macOS, Windows, Linux) have their platform setup in place but are deferred: not yet built or verified on a device.

**Decisions to keep:**
- applicationId `com.davideccia.myvehicles`. drift started at `schemaVersion = 1` with the v6 table layout and is now at 2 (time-based reminders; upgrades tested in `migration_test.dart`); on desktop the DB lives in the app support directory.
- Business rules, each covered by a test: service types can't be deleted while services or reminders use them; prices, liters and amounts must be > 0 and the vehicle year within 1886..current year + 1; edits skip the odometer check; editing the backup URL or API key resets every backup state.
- A service reminder has a km threshold (`every`), a calendar interval (`interval_value` + `interval_unit` `DAYS`/`MONTHS`/`YEARS`, max 10 years) or both, due at whichever comes first. The time anchor is the last service of that type, else the vehicle's purchase date, else the reminder's `created_at`; due soon from 90% of the interval, overdue from the due date itself. "Today" is injected as an epoch-day `int Function()`; the reminders ViewModel re-reads it on app resume.
- Overdue reminder notifications (`flutter_local_notifications`), opt-in from Settings, Android/iOS/macOS only (no-op elsewhere). No background work: the `ReminderNotificationScheduler` use case re-plans on every data/settings change, on start and on resume (`planReminderNotifications` in `lib/domain/reminder_notifications.dart`). Slots are 10:00 local: an overdue reminder gets one daily repeating notification from the next slot; a future time due date gets 7 one-shots (due day + 6), because a daily repeat can't start on a future date in the plugin. Text has no day counters (fixed once scheduled). Pending requests are capped (64 on iOS/macOS). A revoked permission turns the setting off (checked at start and on resume). Tapping opens `/services/reminders?vehicle=<id>`.
- Brand palette always (no dynamic colour); charts with `fl_chart`; backup API key stored in `shared_preferences`.

**Out of scope:** attachments and Android Auto/CarPlay.

**Platforms:** the app targets every Flutter platform, mobile first, so shared code and packages stay portable.

## Commands

```bash
flutter pub get
flutter analyze
flutter test                                   # all tests
flutter test test/path/to/file_test.dart       # one file
flutter test --name "substring of test name"   # one test
flutter run
dart run build_runner build   # after editing drift tables/DAO annotations (the old --delete-conflicting-outputs flag is gone)
```

## Conventions that are easy to get wrong

- Material comes from the decoupled `material_ui` package: import `package:material_ui/material_ui.dart`, as `lib/main.dart` does. Before adding a package, check it is built on `material_ui` (no Material types from `package:flutter/material.dart` in its API: they are distinct classes, e.g. a second `Theme`). `go_router` does so from 18.0. Known harmless cases: `provider`'s dependency `nested` imports `flutter/material.dart` internally but exposes no Material types; `fl_chart` (reports charts) imports it `show Theme` only in `CandlestickChart`, which the app doesn't use, and exposes no Material types.
- The DB layout is fixed (table/column names, enum names stored as `PETROL`/`DIESEL`/`LITERS`, dates as **epoch-day** integers built in UTC). Backup JSON is snake_case rows of these tables and the server (`my_vehicles-backup-agent` ≥ 0.3.0) checks schema version `"7"`, so a rename breaks restore compatibility and app and server upgrade together.
- Integrity is app-enforced: there are no DB foreign keys or cascades. A vehicle can't be deleted while refuels, services or reminders reference it.
- Italian is the default locale (template ARB); English is the second. Prices are always `€`, dates always `dd/MM/yyyy`.
- **Flutter best practices**: stored data stays compatible; architecture, structure, naming, packages and visual design follow Flutter/Dart best practices. The look is defined by the theme tokens in `lib/ui/core/themes/` and the shared widgets in `lib/ui/core/widgets/`; reuse them. For UI work, load the `ui-ux-pro-max` skill.

## Architecture

Official Flutter architecture guide, as in its `compass_app` sample (skill `flutter-apply-architecture-best-practices`).

- **Layers**: UI (views + ViewModels) → domain (models, optional use cases) → data (repositories + services). Each layer uses only the one below it; views reach data only through their ViewModel.
- **ViewModels** extend `ChangeNotifier`, take repositories/use cases by constructor, hold no `BuildContext`, and expose immutable state plus a `Command0`/`Command1` (`lib/utils/command.dart`) per user action. Views rebuild with `ListenableBuilder`. A ViewModel cancels its stream subscriptions in `dispose()`.
- **Results**: fallible operations return `Result<T>` (`lib/utils/result.dart`), matched with an exhaustive `switch`; typed failures (e.g. odometer too low, plate taken) are sealed classes.
- **Repositories** are the single source of truth per entity: they expose `Stream`s (drift `watch`) and `Future<Result<T>>`, and map rows to domain models. **Services** are stateless wrappers over one external thing: the drift database and its DAOs, the backup HTTP client, the settings store.
- **DI**: `provider`. `lib/config/dependencies.dart` (`providersLocal()`) declares services, repositories (typed by their interface) and use cases as providers above `MaterialApp.router` in `main()`. Route builders create each ViewModel with `context.read` and pass it to the view by constructor, so widget tests build views with fakes and no providers.
- **List screens** share `lib/ui/core`: `ContentInset`/`ContentLayout` for width and bottom padding per window class, `PagedSliverList` + `StateSliver` for paged lists (`PagedList.loadMore` ignores repeats), `context.formatters` for display formats, and `showMessageSnackBar` (each shell branch has its own `ScaffoldMessenger`, so snackbars float in the screen's Scaffold).
- **Routing**: `go_router` with a `StatefulShellRoute` for the 5 tabs (indexed stack built by the adaptive shell via `navigatorContainerBuilder`, so each branch gets its own primary-action slot). Sub-screens (e.g. service types, reminders) are child routes inside their tab's branch. The router lives in `lib/routing/router.dart` (imported only by `main.dart`), path constants in `lib/routing/routes.dart` (what views navigate with; `Routes.serviceRemindersFor` / `parseServiceReminders` build and validate the reminders location with `?vehicle=`, used as notification payload). Notification taps and the launch payload are handled in `router.dart`. A screen's add action is a `PrimaryActionFab` (`lib/ui/core/widgets/primary_action.dart`): floating on compact, moved into the rail by the shell on wider windows.
- **Layout** (`test/` mirrors `lib/`):
  ```
  lib/config/ routing/ utils/
  lib/data/services/<service>/       drift tables + DAOs under services/database/
  lib/data/repositories/
  lib/domain/models/                 entities and enums (FuelType: lowerCamel values + wireName)
  lib/domain/use_cases/              logic spanning repositories (e.g. odometer guard); the only domain code that may import lib/data, and only repository interfaces
  lib/domain/reports/                pure report calculations (one file per concern), `buildReport` facade
  lib/domain/*.dart                  pure helpers: formatters, decimal input, validators
  lib/ui/core/themes/ core/widgets/  shared theme and widgets
  lib/ui/<feature>/view_models/ views/   vehicles, refuels, services, service_types, reminders, reports, settings, shell
  ```
- **Portability** (every platform): `lib/domain` is pure Dart; `lib/domain` and `lib/ui` stay free of `dart:io`. Platform-specific code sits behind an interface in `lib/data/services`, picked with `kIsWeb` / `defaultTargetPlatform`.
- **Guard**: `test/architecture_test.dart` fails on any import that breaks these layer, portability or `material_ui` rules; when a rule here changes, change it there too.

## Skills

Dart/Flutter skills live in `.agents/skills/` (mirrored in `.claude/skills/`, pinned by `skills-lock.json`).
