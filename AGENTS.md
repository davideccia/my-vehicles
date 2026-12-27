# AGENTS.md

My Vehicles: a vehicle maintenance tracker (vehicles, refuels, services, service types, odometer reminders, reports, settings with self-hosted backup/restore). This repo is a from-scratch **Flutter rewrite** of the Kotlin/Jetpack Compose app at `github.com/davideccia/my-vehicles-an`, cloned read-only at `~/Downloads/my-vehicles-an` (clone it there if missing). The Kotlin code is the behaviour spec; where its own docs (`DB.md`, `AGENTS.md`) disagree with its code, the code wins.

## Rewrite plan

- **Start every task from `docs/00-roadmap.md`**: build order, the doc that specifies each step, the skills to load per step, and the open decisions (D1–D5) to settle first.
- Specs per area: `docs/01-data-layer.md` (drift schema, DAO SQL, seeder), `docs/02-domain-logic.md` (validation, odometer rules, ViewModels), `docs/03-backup-settings-i18n.md` (backup API contract, settings, ARB conversion), `docs/04-ui.md` (navigation, screens, dialogs, theme), `docs/05-platform-build.md` (Android config, signing, Makefile, upgrade path).
- Tick a step's checkbox in its doc when it is done; record any decision in the roadmap's decisions table.

**v1 scope:** attachments and Android Auto/CarPlay are out of scope. Reports are redesigned from scratch (roadmap phase R).

## Commands

```bash
flutter pub get
flutter analyze
flutter test                                   # all tests
flutter test test/path/to/file_test.dart       # one file
flutter test --name "substring of test name"   # one test
flutter run
dart run build_runner build --delete-conflicting-outputs   # after editing drift tables/DAOs
```

## Conventions that are easy to get wrong

- Material comes from the decoupled `material_ui` package: import `package:material_ui/material_ui.dart`, as `lib/main.dart` does.
- The DB layout mirrors the Kotlin Room schema v6 exactly (table/column names, enum names stored as `PETROL`/`DIESEL`/`LITERS`, dates as **epoch-day** integers built in UTC). Backup JSON is snake_case rows of these tables and the server checks schema version `"6"`, so a rename breaks restore compatibility.
- Integrity is app-enforced: there are no DB foreign keys or cascades. A vehicle can't be deleted while refuels, services or reminders reference it.
- Italian is the default locale (template ARB); English is the second. Prices are always `€`, dates always `dd/MM/yyyy`.
- UI uses stock Material 3 with dynamic color and default component parameters; spacing comes from the shared `Defaults` tokens (`docs/04-ui.md` §5). For UI work, load the `ui-ux-pro-max` skill.
- Architecture: layered data → domain → UI, ChangeNotifier ViewModels, dependencies wired by hand in `main()` with no DI framework.

## Skills

Dart/Flutter skills live in `.agents/skills/` (mirrored in `.claude/skills/`, pinned by `skills-lock.json`). The roadmap maps them to steps.
