# 00 - Roadmap: Flutter rewrite of My Vehicles

The build order for the whole rewrite. Each step points to the doc that specifies it (`01`–`05`) and names the skills to load before starting it. A step is done when its checks in the source doc pass and `flutter analyze` + `flutter test` are green.

Source app: `~/Downloads/my-vehicles-an` (Kotlin/Compose, read-only; clone `github.com/davideccia/my-vehicles-an` there if missing).

**Out of scope for v1:** attachments, Android Auto / CarPlay. Reports are **redesigned from scratch** (phase R): the Kotlin reports in `02` §5 and `04` are input for the redesign, not a spec to port.

Where two docs describe the same work, the step below names the one that owns it; the other doc's step is merged into it.

## Open decisions (settle before the phase that needs them)

| # | Decision | Needed by | Options / default |
|---|---|---|---|
| D1 | **Upgrade path** from the installed Kotlin app | Step 1.5 | (a) in-place update: same `applicationId` `com.davideccia.myvehicles_an` + same keystore, drift opens the Room file `myvehicles.db` at `schemaVersion = 6` (`05` §1.1, recommended); (b) fresh install with drift `schemaVersion = 1`, data moved via backup/restore (`01` §0). |
| D2 | Settings migration (Kotlin DataStore is protobuf, unreadable from Dart) | Step 3.4 | reset to defaults (simple) or one-shot native migrator via MethodChannel. Only relevant with D1(a). |
| D3 | Backup API key storage | Step 3.4 | `shared_preferences` (parity) or `flutter_secure_storage`. |
| D4 | Kotlin quirks: keep or fix — edits skip the odometer check; service types have no delete guard; URL/API key edits reset different backup states | Phases 2, 3 | default keep; each deviation gets its own test (`02` Step 2.18). |
| D5 | Platform scope | Phase 5 | Android only (`05` §1.7, recommended) vs adding iOS. |

## Phase 0 — Foundations

| Step | What | Skills |
|---|---|---|
| 0.1 | Lay out the layered structure (`lib/data`, `lib/domain`, `lib/ui`), confirm ChangeNotifier ViewModels + manual wiring (`02` §7) and `go_router` (`04` §6). Record the decision in `AGENTS.md`. | `flutter-apply-architecture-best-practices`, `codebase-design` |
| 0.2 | Add base deps in one go (`04` Step 4.1, `01` Step 1.1, `03` Step 3.1); resolve conflicts on Dart ^3.14. | `dart-resolve-package-conflicts` |
| 0.3 | Tighten `analysis_options.yaml`; analyzer clean. | `dart-run-static-analysis` |

## Phase 1 — Data layer (`01`)

| Step | What | Skills |
|---|---|---|
| 1.2 | Enums `FuelType`, `FuelUnit` (UPPERCASE wire names). | `dart-add-unit-test`, `dart-use-pattern-matching` |
| 1.3 | Epoch-day helpers + `epochDayRange`. | `tdd`, `dart-add-unit-test` |
| 1.4 | The 5 drift tables, exact v6 names. | `dart-add-unit-test` |
| 1.5 | `AppDatabase` (schemaVersion per **D1**), DB path from `05` Step 5.3, WAL pragmas. | `dart-use-path-package`, `dart-add-unit-test` |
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

Every step in this phase: load `ui-ux-pro-max` first.

| Step | What | Skills |
|---|---|---|
| 4.3 | Theme: dynamic color + seed fallback, `Defaults` spacing, theme mode. | `ui-ux-pro-max`, `design-system` |
| 4.4 | Vehicle colour helpers + predefined palette. | `ui-ux-pro-max`, `dart-add-unit-test` |
| 4.5 | Service-type icon registry (65 keys) + MDI SVG assets. | `ui-ux-pro-max`, `dart-add-unit-test` |
| 4.6 | Shared components, each with a widget test and a preview. | `ui-ux-pro-max`, `flutter-add-widget-test`, `flutter-add-widget-preview` |
| 4.7 | Confirm/progress dialogs (owns `03` Step 3.15). | `ui-ux-pro-max`, `flutter-add-widget-test` |
| 4.8–4.10 | Form dialogs (vehicle, refuel, service, service type, reminder) + ported dialog tests. | `ui-ux-pro-max`, `flutter-add-widget-test`, `flutter-fix-layout-issues` |
| 4.11 | Adaptive shell: NavigationBar < 600dp, NavigationRail ≥ 600dp; `StatefulShellRoute` with 5 tabs. | `ui-ux-pro-max`, `flutter-setup-declarative-routing`, `flutter-build-responsive-layout` |
| 4.12–4.14 | Vehicles, Refuels, Services (+ service types and reminders sub-routes) screens. | `ui-ux-pro-max`, `flutter-build-responsive-layout`, `flutter-add-widget-test` |
| 4.16 | Settings screen + backup section UI (owns `03` Step 3.14). | `ui-ux-pro-max`, `flutter-add-widget-test` |
| 4.17 | Wire real data (= `02` Step 2.19). | `ui-ux-pro-max`, `flutter-add-integration-test`, `run` |
| 4.18 | Accessibility and polish. | `ui-ux-pro-max`, `flutter-fix-layout-issues` |

`04` Step 4.15 is replaced by phase R. `04` Step 4.19 merges into `05` Step 5.4.

## Phase 5 — Backup / restore (`03`)

| Step | What | Skills |
|---|---|---|
| 3.7 | Backup URL validator. | `tdd`, `dart-add-unit-test` |
| 3.8 | DTOs + error types. | `flutter-implement-json-serialization`, `dart-use-pattern-matching` |
| 3.9 | `BackupApi` over `http` with `MockClient` tests. | `flutter-use-http-package`, `dart-add-unit-test` |
| 3.11–3.12 | Backup (5 POSTs, fail-fast) and restore (download all, one transaction). | `tdd`, `dart-add-unit-test` |
| 3.13 | `SettingsController` state machines (ping/backup/restore). | `dart-use-pattern-matching`, `tdd` |
| 3.17 | End-to-end against a local fake `HttpServer`. | `flutter-add-integration-test` |

`03` Step 3.16 (network config) merges into `05` Step 5.1 (+ the iOS part only if **D5** adds iOS).

## Phase R — Reports, redesigned from scratch

Input: the Kotlin metric inventory in `02` §5 and the reports inventory in `04`. Output: a new spec written to `docs/06-reports.md` in Step R.1, before any code.

| Step | What | Skills |
|---|---|---|
| R.1 | Decide what the reports answer (questions, metrics, filters, periods) with the user; write `docs/06-reports.md` with exact formulas and edge cases. Done when the user approves the doc. | `grilling`, `domain-modeling` |
| R.2 | Visual design: layout, chart types, empty/loading states; pick a chart package if needed. Prototype before building. | `ui-ux-pro-max`, `dataviz`, `prototype` |
| R.3 | Report queries (drift) + pure domain calculations, test-first with numeric fixtures. | `tdd`, `dart-add-unit-test` |
| R.4 | `ReportsViewModel` (filters, per-section loading/empty/error). | `flutter-apply-architecture-best-practices`, `dart-use-pattern-matching`, `tdd` |
| R.5 | Reports screen + widgets, responsive. | `ui-ux-pro-max`, `dataviz`, `flutter-build-responsive-layout`, `flutter-add-widget-test` |

## Phase 6 — Platform and release (`05`)

| Step | What | Skills |
|---|---|---|
| 5.1 | Android identity/build config (applicationId per **D1**), INTERNET + cleartext config. | `run` |
| 5.2 | Signing from `keystore.properties`. | — |
| 5.3 | DB path contract (do before Step 1.5). | `dart-use-path-package`, `dart-add-unit-test` |
| 5.4 | Icons, splash, edge-to-edge (owns `04` Step 4.19). | `ui-ux-pro-max`, `flutter-add-widget-test` |
| 5.5–5.6 | Version + Makefile + `make release`. | `dart-run-static-analysis` |
| 5.7–5.8 | In-place upgrade test + legacy DB guard (only with **D1**(a)). | `flutter-add-integration-test`, `diagnosing-bugs` |
| 5.9 | Release smoke test. | `run` |
| 5.10 | Platform folder cleanup per **D5** (ask the owner first). | — |

Before each merge: `code-review`; for cleanup passes: `simplify`.
