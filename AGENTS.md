# AGENTS.md

My Vehicles: a vehicle maintenance tracker (vehicles, refuels, services, service types, odometer reminders, reports, settings with self-hosted backup/restore). This repo is a from-scratch **Flutter rewrite** of the Kotlin/Jetpack Compose app at `github.com/davideccia/my-vehicles-an`, cloned read-only at `~/Downloads/my-vehicles-an` (clone it there if missing). The Kotlin code is the behaviour spec; where its own docs (`DB.md`, `AGENTS.md`) disagree with its code, the code wins.

## Rewrite plan

- **Start every task from `docs/00-roadmap.md`**: build order, the doc that specifies each step, the skills to load per step, and the open decisions (D1–D5) to settle first.
- Specs per area: `docs/01-data-layer.md` (drift schema, DAO SQL, seeder), `docs/02-domain-logic.md` (validation, odometer rules, ViewModels), `docs/03-backup-settings-i18n.md` (backup API contract, settings, ARB conversion), `docs/04-ui.md` (navigation, screens, dialogs, theme), `docs/05-platform-build.md` (Android config, signing, Makefile, upgrade path).
- Tick a step's checkbox in its doc when it is done; record any decision in the roadmap's decisions table.

**v1 scope:** attachments and Android Auto/CarPlay are out of scope. Reports are redesigned from scratch (roadmap phase R).

**Platforms:** the app targets every Flutter platform, mobile first. Android ships first, then iOS, desktop and web, so shared code and packages stay portable (`docs/05-platform-build.md` §1.7).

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

- Material comes from the decoupled `material_ui` package: import `package:material_ui/material_ui.dart`, as `lib/main.dart` does. Before adding a package, check it is built on `material_ui` (no Material types from `package:flutter/material.dart` in its API: they are distinct classes, e.g. a second `Theme`). `go_router` does so from 18.0. Known harmless cases: `provider`'s dependency `nested` imports `flutter/material.dart` internally but exposes no Material types; `fl_chart` (reports charts) imports it `show Theme` only in `CandlestickChart`, which the app doesn't use, and exposes no Material types (`docs/07-design-system.md` §11.9).
- The DB layout mirrors the Kotlin Room schema v6 exactly (table/column names, enum names stored as `PETROL`/`DIESEL`/`LITERS`, dates as **epoch-day** integers built in UTC). Backup JSON is snake_case rows of these tables and the server checks schema version `"6"`, so a rename breaks restore compatibility.
- Integrity is app-enforced: there are no DB foreign keys or cascades. A vehicle can't be deleted while refuels, services or reminders reference it.
- Italian is the default locale (template ARB); English is the second. Prices are always `€`, dates always `dd/MM/yyyy`.
- **Same features, Flutter best practices for everything else**: every Kotlin feature must exist (checklist at the end of `docs/00-roadmap.md`) and stored data stays compatible. Architecture, structure, naming, packages and visual design follow Flutter/Dart best practices and the per-step skills, not the Kotlin code; where a doc prescribes a Kotlin-shaped implementation, the best practice wins. The look comes from `docs/07-design-system.md` (roadmap Step 4.0). For UI work, load the `ui-ux-pro-max` skill.
- Architecture: see the section below; it wins over the structure, file paths and wiring suggested in `docs/01`–`05`.

## Architecture

Official Flutter architecture guide, as in its `compass_app` sample (skill `flutter-apply-architecture-best-practices`). Decided in roadmap Step 0.1.

- **Layers**: UI (views + ViewModels) → domain (models, optional use cases) → data (repositories + services). Each layer uses only the one below it; views reach data only through their ViewModel.
- **ViewModels** extend `ChangeNotifier`, take repositories/use cases by constructor, hold no `BuildContext`, and expose immutable state plus a `Command0`/`Command1` (`lib/utils/command.dart`) per user action. Views rebuild with `ListenableBuilder`. A ViewModel cancels its stream subscriptions in `dispose()`.
- **Results**: fallible operations return `Result<T>` (`lib/utils/result.dart`), matched with an exhaustive `switch`; typed failures (e.g. odometer too low, plate taken) are sealed classes.
- **Repositories** are the single source of truth per entity: they expose `Stream`s (drift `watch`) and `Future<Result<T>>`, and map rows to domain models. **Services** are stateless wrappers over one external thing: the drift database and its DAOs, the backup HTTP client, the settings store.
- **DI**: `provider`. `lib/config/dependencies.dart` (`providersLocal()`) declares services, repositories (typed by their interface) and use cases as providers above `MaterialApp.router` in `main()`. Route builders create each ViewModel with `context.read` and pass it to the view by constructor, so widget tests build views with fakes and no providers.
- **List screens** share `lib/ui/core`: `ContentInset`/`ContentLayout` for width and bottom padding per window class, `PagedSliverList` + `StateSliver` for paged lists (`PagedList.loadMore` ignores repeats), `context.formatters` for display formats, and `showMessageSnackBar` (each shell branch has its own `ScaffoldMessenger`, so snackbars float in the screen's Scaffold).
- **Routing**: `go_router` with a `StatefulShellRoute` for the 5 tabs (indexed stack built by the adaptive shell via `navigatorContainerBuilder`, so each branch gets its own primary-action slot). Sub-screens (e.g. service types, reminders) are child routes inside their tab's branch. The router lives in `lib/routing/router.dart` (imported only by `main.dart`), path constants in `lib/routing/routes.dart` (what views navigate with). A screen's add action is a `PrimaryActionFab` (`lib/ui/core/widgets/primary_action.dart`): floating on compact, moved into the rail by the shell on wider windows.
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
- **Portability** (every platform, `docs/05` §1.7): `lib/domain` is pure Dart; `lib/domain` and `lib/ui` stay free of `dart:io`. Platform-specific code sits behind an interface in `lib/data/services`, picked with `kIsWeb` / `defaultTargetPlatform`.
- **Guard**: `test/architecture_test.dart` fails on any import that breaks these layer, portability or `material_ui` rules; when a rule here changes, change it there too.

## Skills

Dart/Flutter skills live in `.agents/skills/` (mirrored in `.claude/skills/`, pinned by `skills-lock.json`). The roadmap maps them to steps.
