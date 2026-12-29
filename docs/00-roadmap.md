# 00 - Roadmap: Flutter rewrite of My Vehicles

The build order for the whole rewrite. Each step points to the doc that specifies it (`01`–`05`) and names the skills to load before starting it. A step is done when its checks in the source doc pass and `flutter analyze` + `flutter test` are green.

Source app: `~/Downloads/my-vehicles-an` (Kotlin/Compose, read-only; clone `github.com/davideccia/my-vehicles-an` there if missing).

**Same features, Flutter best practices for everything else.** Every Kotlin feature must exist in the Flutter app (checklist at the end of this file), except the scope changes below, and stored data stays compatible (DB layout, backup JSON). Everything else (architecture, state management, naming, project structure, package choices, visual design) follows Flutter/Dart best practices and the skills listed per step, not the Kotlin code. Where a doc prescribes a Kotlin-shaped implementation, the best practice wins. The new visual design is defined in Step 4.0.

**Out of scope for v1:** attachments, Android Auto / CarPlay. Reports are **redesigned from scratch** (phase R): the Kotlin reports in `02` §5 and `04` are input for the redesign, not a spec to port.

**Work directly on `main`**: no feature branches; commit each finished step (or group of steps) on `main`.

Where two docs describe the same work, the step below names the one that owns it; the other doc's step is merged into it. In docs `01`–`05`, `- [-]` marks a step that is merged into another, superseded by phase R or out of scope (see the notes under each phase below).

## Open decisions (settle before the phase that needs them)

| # | Decision | Needed by | Options / default |
|---|---|---|---|
| D1 | **Upgrade path** from the installed Kotlin app | Step 1.5 | **Decided: (b) fresh install.** drift starts at `schemaVersion = 1` with the v6 table layout in its default location (`driftDatabase(name: 'myvehicles')`; on desktop the app support directory instead of the visible Documents folder, decided 2026-12-29); users move their data with backup (Kotlin app) → restore (Flutter app) through the backup agent (`01` §0). No in-place upgrade: Steps 5.7–5.8 are dropped and Step 5.3 shrinks to drift's default path. **applicationId: `com.davideccia.myvehicles`** (new id, decided 2026-12-29): the Flutter app installs side by side with the Kotlin app (`com.davideccia.myvehicles_an`), so any keystore works and the move is backup → restore, then uninstall Kotlin. Version numbering restarts at `1.0.0+1`. |
| D2 | Settings migration (Kotlin DataStore is protobuf, unreadable from Dart) | Step 3.4 | **Decided** by D1(b): nothing to migrate, settings start at defaults. |
| D3 | Backup API key storage | Step 3.4 | **Decided: `shared_preferences`** (Kotlin parity, no extra dependency), next to URL, locale and theme mode. |
| D4 | Kotlin quirks: keep or fix — edits skip the odometer check; service types have no delete guard; URL/API key edits reset different backup states | Phases 2, 3 | **Decided** (domain): (1) edits keep skipping the odometer check (Kotlin parity); (2) **fix**: service-type delete is blocked while services or reminders reference it (`HasServices`/`HasReminders`, like the vehicle guard); (3) **fix**: prices, liters and amount must be > 0, vehicle year within 1886..current year + 1. Phase 5: URL/API key edits reset every backup state (a harmless deviation: Kotlin's URL edit leaves the restore state alone; decided in Step 3.13). Each deviation gets its own test (`02` Step 2.18). |
| D5 | Platform scope | — | **Decided:** all platforms, mobile first; Android ships first, then iOS, desktop, web (`05` §1.7). |
| D6 | Architecture, state management, DI, routing | Step 0.1 | **Decided:** official Flutter architecture guide: MVVM with `ChangeNotifier` ViewModels + `Command`/`Result`, DI with `provider`, `go_router` ^18 (first `material_ui` release) with `StatefulShellRoute`. Details and folder layout: `AGENTS.md` § Architecture. |
| D7 | Dynamic colour (Android 12+ wallpaper) | Step 4.3 | **Decided: brand palette always** (no dynamic colour, `dynamic_color` dropped). Other Step 4.0 choices: `07-design-system.md` §10. |
| D8 | Chart package | Step R.2 | **Decided: `fl_chart` ^1.3.2** behind two app widgets in `lib/ui/reports/views/charts/`; its one internal `flutter/material.dart` import (`show Theme`, candlestick chart only) exposes no Material types: same harmless case as `nested`. Fallback: `CustomPainter` (`07` §11.9). |

## Phase 0 — Foundations

| Step | What | Skills |
|---|---|---|
| 0.1 | Choose architecture, state management, DI and routing per the official Flutter architecture guide (`02` §7 and `04` §6 are input, not decisions); lay out the project structure. Record the choices in `AGENTS.md`. | `flutter-apply-architecture-best-practices`, `codebase-design` |
| 0.2 | Add base deps in one go, each supporting all Flutter platforms (`05` §1.7) (`04` Step 4.1, `01` Step 1.1, `03` Step 3.1); resolve conflicts on Dart ^3.14. | `dart-resolve-package-conflicts` |
| 0.3 | Tighten `analysis_options.yaml`; analyzer clean. | `dart-run-static-analysis` |

## Phase 1 — Data layer (`01`)

| Step | What | Skills |
|---|---|---|
| 1.2 | Enums `FuelType`, `FuelUnit` (lowerCamel values, UPPERCASE wire names). | `dart-add-unit-test`, `dart-use-pattern-matching` |
| 1.3 | Epoch-day helpers + `epochDayRange`. | `tdd`, `dart-add-unit-test` |
| 1.4 | The 5 drift tables, exact v6 names. | `dart-add-unit-test` |
| 1.5 | `AppDatabase` (`schemaVersion = 1` per **D1**(b)), drift's default DB location, `kBackupSchemaVersion = 6`. | `dart-use-path-package`, `dart-add-unit-test` |
| 1.6–1.8, 1.10–1.11 | One DAO per step, Kotlin DAO tests ported + new ones. (1.9 is superseded by phase R; in 1.10 skip the report queries.) | `tdd`, `dart-add-unit-test` |
| 1.12 | Repositories (owns `02` Step 2.6 too) + ported repository tests. | `dart-add-unit-test`, `dart-generate-test-mocks` |
| 1.13 | Vehicle delete guard + duplicate-plate mapping. | `tdd`, `dart-use-pattern-matching` |
| 1.14 | Backup data hooks + snake_case mappers (`03` Step 3.10 merges here). | `flutter-implement-json-serialization`, `dart-add-unit-test` |
| 1.15 | Seeder with injectable `now`. | `dart-add-unit-test` |
| 1.16 | Schema guard test against the v6 layout; analyzer clean. | `dart-run-static-analysis`, `dart-collect-coverage` |

`01` Step 1.17 (DI) moves to Step 2.17.

## Phase 2 — Domain logic (`02`)

| Step | What | Skills |
|---|---|---|
| 2.1 | Domain models. | `dart-use-primary-constructors`, `dart-write-documentation` |
| 2.2 + 2.20 | Decimal input parse/format. | `tdd`, `dart-add-unit-test` |
| 2.3 + 2.29 | Formatters (`€`, `dd/MM/yyyy`, locale) — owns `03` Step 3.6. | `tdd`, `dart-add-unit-test` |
| 2.5 | Data-source interfaces consumed by repositories. | `codebase-design` |
| 2.9 + 2.23 | OdometerGuard, ReminderProgress, refuel liters calculator. | `tdd`, `dart-add-unit-test` |
| 2.10 | Sealed results `SaveRecordResult`, `DeleteVehicleError`, `SaveVehicleError` (`ReportSection` moves to phase R). | `dart-use-pattern-matching` |
| 2.11–2.13 + 2.24–2.26 | ViewModels for vehicles, refuels, services, types, reminders; ported odometer tests. | `flutter-apply-architecture-best-practices`, `dart-generate-test-mocks`, `tdd` |
| 2.15 + 2.28 | Pure form validators. | `tdd`, `dart-add-unit-test` |
| 2.17 | Manual wiring `AppDependencies` in `main()` (owns `01` Step 1.17). | `flutter-apply-architecture-best-practices` |
| 2.18 | Apply **D4**; one test per deviation. | `grilling`, `tdd` |

Steps 2.4, 2.7, 2.8, 2.14, 2.22, 2.27 belong to phase R. Step 2.19 (wiring ViewModels into screens) is done inside phase 4.

## Phase 3 — Localization and settings (`03`)

| Step | What | Skills |
|---|---|---|
| 3.1 | `flutter_localizations`, `intl`, `generate: true`, `l10n.yaml`. | `flutter-setup-localization` |
| 3.2–3.3 | `strings.xml` → ARB (Italian is the template/default, English second; skip `car_*`), key-parity test. Owns `04` Step 4.2. | `flutter-setup-localization`, `dart-add-unit-test` |
| 3.4 | `AppSettings` store (apply **D2**, **D3**). | `dart-add-unit-test`, `dart-generate-test-mocks` |
| 3.5 | Locale + theme mode wired into `MaterialApp`. | `flutter-setup-localization`, `flutter-add-widget-test` |

## Phase 4 — UI (`04`)

Every step in this phase: load `ui-ux-pro-max` first. `04` specifies what each screen and dialog must *do*; how it looks comes from Step 4.0.

| Step | What | Skills |
|---|---|---|
| 4.0 | Define the new visual design: style, colour scheme (light/dark, dynamic-colour policy), typography, spacing tokens, component patterns, navigation look; mobile first, adaptive up to desktop/web. Prototype the main screens, write the result to `docs/07-design-system.md`. Done when the user approves it. **Done** (approved 2026-12-28; prototype in `docs/design/prototype/`). | `ui-ux-pro-max`, `design-system`, `prototype`, `flutter-build-responsive-layout` |
| 4.3 | Theme and design tokens from `07-design-system.md`, theme mode. **Done**. | `ui-ux-pro-max`, `design-system` |
| 4.4 | Vehicle colour helpers + palette (hex values stay compatible with stored data). **Done**. | `ui-ux-pro-max`, `dart-add-unit-test` |
| 4.5 | Service-type icon registry: all 62 stored keys resolve to an icon of the new icon set. **Done**. | `ui-ux-pro-max`, `dart-add-unit-test` |
| 4.6 | Shared components, each with a widget test and a preview. **Done**. | `ui-ux-pro-max`, `flutter-add-widget-test`, `flutter-add-widget-preview` |
| 4.7 | Confirm/progress dialogs (owns `03` Step 3.15). **Done**. | `ui-ux-pro-max`, `flutter-add-widget-test` |
| 4.8–4.10 | Form dialogs (vehicle, refuel, service, service type, reminder) + ported dialog tests. **Done**. | `ui-ux-pro-max`, `flutter-add-widget-test`, `flutter-fix-layout-issues` |
| 4.11 | Adaptive shell: NavigationBar < 600dp, NavigationRail ≥ 600dp; `StatefulShellRoute` with 5 tabs. **Done**. | `ui-ux-pro-max`, `flutter-setup-declarative-routing`, `flutter-build-responsive-layout` |
| 4.12–4.14 | Vehicles, Refuels, Services (+ service types and reminders sub-routes) screens. 4.12 **Done**. 4.13 **Done**. 4.14 **Done**. | `ui-ux-pro-max`, `flutter-build-responsive-layout`, `flutter-add-widget-test` |
| 4.16 | Settings screen + backup section UI (owns `03` Step 3.14). **Done** (backup calls go to a placeholder `BackupRepository` until phase 5). | `ui-ux-pro-max`, `flutter-add-widget-test` |
| 4.17 | Wire real data (= `02` Step 2.19). **Done** (Reminders/Reports shared filter moves to phase R). New refuel/service/reminder forms preselect the vehicle the list is filtered to (deviation from "default: first vehicle"). | `ui-ux-pro-max`, `flutter-add-integration-test`, `run` |
| 4.18 | Accessibility and polish. **Done** (light `error` darkened #B3402F → #AB3A29 for 4.5:1 on dialogs, approved by the user 2026-12-28). | `ui-ux-pro-max`, `flutter-fix-layout-issues` |

`04` Step 4.15 is replaced by phase R. `04` Step 4.19 merges into `05` Step 5.4.

## Phase 5 — Backup / restore (`03`)

| Step | What | Skills |
|---|---|---|
| 3.7 | Backup URL validator. **Done** (in Step 4.16). | `tdd`, `dart-add-unit-test` |
| 3.8 | DTOs + error types. **Done**. | `flutter-implement-json-serialization`, `dart-use-pattern-matching` |
| 3.9 | `BackupApi` over `http` with `MockClient` tests. **Done**. | `flutter-use-http-package`, `dart-add-unit-test` |
| 3.11–3.12 | Backup (5 POSTs, fail-fast) and restore (download all, one transaction). **Done** (`BackupRepositoryRemote`). | `tdd`, `dart-add-unit-test` |
| 3.13 | `SettingsController` state machines (ping/backup/restore). **Done** (in `SettingsViewModel`; D4 URL/key reset kept). | `dart-use-pattern-matching`, `tdd` |
| 3.17 | End-to-end against a local fake `HttpServer`. **Done** (`test/backup_e2e_test.dart`). | `flutter-add-integration-test` |

`03` Step 3.16 (network config): the Android part merges into `05` Step 5.1, the other platforms into `05` Steps 5.10–5.12.

## Phase R — Reports, redesigned from scratch

Input: the Kotlin metric inventory in `02` §5 and the reports inventory in `04`. Output: a new spec written to `docs/06-reports.md` in Step R.1, before any code.

| Step | What | Skills |
|---|---|---|
| R.1 | Decide what the reports answer (questions, metrics, filters, periods) with the user; write `docs/06-reports.md` with exact formulas and edge cases. Done when the user approves the doc. **Done** (approved 2026-12-28; Reports' vehicle filter is independent from Reminders). | `grilling`, `domain-modeling` |
| R.2 | Visual design: layout, chart types, empty/loading states; pick a chart package if needed. Prototype before building. **Done** (approved 2026-12-29; `07` §11, prototype `docs/design/prototype/reports.html`, chart package per **D8**). | `ui-ux-pro-max`, `dataviz`, `prototype` |
| R.3 | Report queries (drift) + pure domain calculations, test-first with numeric fixtures. **Done** (`lib/domain/reports/` + `buildReport`, `ReportsRepository.watchReportData()`; F1–F4 are tests). | `tdd`, `dart-add-unit-test` |
| R.4 | `ReportsViewModel` (filters, per-section loading/empty/error). **Done** (`lib/ui/reports/view_models/reports_view_model.dart`; adds a `ReportsNoVehicles` state). | `flutter-apply-architecture-best-practices`, `dart-use-pattern-matching`, `tdd` |
| R.5 | Reports screen + widgets, responsive. **Done** (`lib/ui/reports/views/reports_screen.dart`, route builds `ReportsViewModel`; with no data in the period the two-column layout pairs Spesa with the notice card; "Spese più alte" uses its tiles when it spans a single medium-width column). | `ui-ux-pro-max`, `dataviz`, `flutter-build-responsive-layout`, `flutter-add-widget-test` |

## Phase 6 — Platform and release (`05`)

| Step | What | Skills |
|---|---|---|
| 5.1 | Android identity/build config (applicationId `com.davideccia.myvehicles`, see **D1**), INTERNET + cleartext config. **Done**. | `run` |
| 5.2 | Signing from `keystore.properties`. **Done**. | — |
| 5.3 | ~~DB path contract~~ dropped by **D1**(b): drift's default location, set in Step 1.5. | — |
| 5.4 | Icons, splash, edge-to-edge (owns `04` Step 4.19). **Done** (device check done in the 5.9 smoke test; predictive back on via `enableOnBackInvokedCallback` in the manifest). | `ui-ux-pro-max`, `flutter-add-widget-test` |
| 5.5–5.6 | Version + Makefile + `make release`. **Done** (`Makefile`, GNU Make 3.81; version stays `1.0.0+1`; release flow verified on a repo copy with `flutter` stubbed). | `dart-run-static-analysis` |
| 5.7–5.8 | ~~In-place upgrade test + legacy DB guard~~ dropped by **D1**(b); the move is covered by the backup/restore end-to-end test (Step 3.17). | — |
| 5.9 | Release smoke test. **Done** with a throwaway key (the real release key check stays for the first real release). | `run` |
| 5.10 | iOS. **Deferred** (2026-12-29: not for now). Setup done, build/device verification pending (needs Xcode / Windows / Linux): bundle id, display name, ATS + local-network text, icons (`05` Step 5.10). | `run`, `flutter-build-responsive-layout`, `ui-ux-pro-max` |
| 5.11 | Desktop: macOS, Windows, Linux. macOS and Windows **deferred** (2026-12-29: not for now); Linux still open. Setup done, build/device verification pending (needs Xcode / Windows / Linux): ids, names, macOS network entitlement, 1280x800 windows, icons; DB in the app support directory on desktop (decided 2026-12-29, `databaseInSupportDirectory`). | `run`, `flutter-build-responsive-layout`, `ui-ux-pro-max` |
| 5.12 | Web (drift wasm, CORS). **Done**. `sqlite3.wasm` (sqlite3 3.9.4) + `drift_worker.js` (drift 2.36.0) in `web/`, brand manifest/icons, CORS and HTTPS caveats documented. Verified in Chrome 157: `--wasm` and JS builds run with no console errors; drift picks `sharedIndexedDb` (or `opfsLocks` with COOP/COEP headers); data persists across reloads and browser restarts; ping, backup and restore round trip against a CORS-enabled agent; without CORS the app shows "Failed to fetch" as an unreachable-server error, no crash. | `run`, `flutter-build-responsive-layout`, `ui-ux-pro-max` |

At the end of each phase: `code-review` of the phase's commits on `main`; for cleanup passes: `simplify`.

## Feature parity checklist

Tick each item once it works in the Flutter app. Source: the Kotlin README and docs `02`–`04`.

- [x] Vehicles: add/edit/delete; brand, model, plate (unique), year, fuel type, fuel unit, purchase date, purchase odometer, colour
- [x] Vehicle delete blocked while refuels, services or reminders reference it, with the matching error message
- [x] Vehicle list shows per-vehicle refuel count, service count and current odometer
- [x] Refuels: add/edit/delete; date, quantity, unit price, total (quantity auto-computed, overridable), place, odometer, tank status with fill indicator
- [x] Services: add/edit/delete; service type, date, amount, place, notes, odometer
- [x] Odometer guard on add: refuel/service odometer can't be below the vehicle's max known odometer (purchase, refuels, services)
- [x] Refuel and service lists filterable by vehicle, paginated/infinite scroll, empty and error states
- [x] Service types: add/edit/delete with an icon picker (search) over the 62 icon keys
- [x] Reminders: add/edit/delete "every N km" per vehicle and service type; progress, remaining/overdue km; overdue warning
- [x] Reports: per the new spec from phase R
- [x] Settings: language Italian/English switched at runtime; theme system/light/dark
- [x] Demo data: load seed data (behind a confirm dialog; Kotlin hides it behind a 5-tap gesture on the Settings title)
- [x] Backup: agent URL + API key with validation; test connection with version check (409 = mismatch); server dashboard stats; backup; restore with confirmation and step progress
- [x] App version shown in Settings
