# 03 - Backup/Restore, Settings, Localization

Source of truth: Kotlin app `~/Downloads/my-vehicles-an` (read-only) and the reference server
`~/Downloads/my-vehicles-an-backup-agent-v2` (Go/Goravel; behavior-compatible with the Android client).
Scope of this doc: `data/remote/*`, `BackupRepository`, `SettingsViewModel`, `BackupSection`, settings datastore, strings.

---------------------------------------------------------------------------------------------------
> **Behaviour spec, not an implementation template.** What the user can see and do, and data compatibility (DB layout, backup JSON), must match. Kotlin structure, naming, page sizes and other internals are reference only: the Flutter code follows Flutter/Dart best practices (see `00-roadmap.md`).

## 1. Backup API contract

### 1.1 Transport
- Base URL: user-entered (e.g. `http://192.168.1.100:3000`). The app appends a trailing `/` if missing, then paths are relative, unprefixed.
- Header on EVERY request (including ping): `x-api-key: <apiKey>` (the app always sends it; the server ignores it on `/ping`).
- Schema version: the app sends `DB_SCHEMA_VERSION` as a **string** (currently `"6"`, Room schema version). In the Flutter app use the Drift/sqflite schema version of the new DB, but it MUST equal the version the server is configured with (`backup.schema_version`). Keep a single constant `kBackupSchemaVersion = 6` unless the DB doc (01) says otherwise; show it in the settings footer ("Versione %1$s (schema %2$d)").
  - GET requests: `?version=6` query param. POST requests: `"version": "6"` field in the JSON body (the server peeks at the body, NOT the query).
- JSON naming: **snake_case** (Gson `LOWER_CASE_WITH_UNDERSCORES` for row fields). Beware: the envelope/response fields are also snake_case on the server (`upserted_count`, `deleted_count`, `service_types`, `service_reminders`, `schema_version`). The Kotlin DTOs are camelCase (`upsertedCount`, `serviceTypes`...) and are parsed with the same snake_case Gson policy, so on the wire they ARE snake_case. In Dart map them explicitly.
- Dates: `LocalDate` is serialized as **epoch-day integer** (days since 1970-01-01, e.g. 20000), NOT ISO string. Nulls serialize as `null`. Same encoding as the Room column. `purchase_date`, `date` (refuel/service) are epoch-day ints.
- Timeouts: none customized; OkHttp defaults (connect 10s, read 10s, write 10s, no call timeout). Replicate (10s each) or use a more generous 30s read timeout for large tables (document the choice).
- Cleartext HTTP is allowed (self-hosted LAN servers): Android `network_security_config.xml` = `<base-config cleartextTrafficPermitted="true"/>`, manifest has `INTERNET` permission.
- No retries, no auth refresh, no gzip handling beyond HTTP client defaults.

### 1.2 Endpoints
| Method | Path | Auth (x-api-key) | Version gate | Notes |
|---|---|---|---|---|
| GET | `/healthcheck` | no | no | liveness only; the app does not use it |
| GET | `/ping?version=6` | no (not enforced) | yes (409) | connectivity + version check |
| GET | `/dashboard/stats?version=6` | yes (401) | yes | remote row counts |
| POST | `/backup/{table}` | yes | yes (body `version`) | replaces table content |
| GET | `/backup/{table}?version=6` | yes | yes | returns whole table |

`{table}` in {`vehicles`, `vehicle_refuels`, `vehicle_service_types`, `vehicle_services`, `vehicle_service_reminders`}.

**GET /ping** response 200:
```json
{"status":"ok","schema_version":"6","timestamp":"2026-12-27T10:00:00.000Z"}
```
App model `PingResponse(status, timestamp)`; UI shows `timestamp` verbatim (string, UTC ISO with ms, not parsed/localized).

**GET /dashboard/stats** response 200:
```json
{"data":{"vehicles":1,"refuels":2,"services":3,"service_types":4,"service_reminders":5}}
```
(all ints). UI tiles: Veicoli, Rifornimenti, Manutenzioni, Tipi serv., Promemoria.

**POST /backup/{table}** request:
```json
{"version":"6","data":[ {row}, ... ]}
```
Response **201 Created** `{"upserted_count":N,"deleted_count":M}`. Semantics: full-table mirror: rows in payload are upserted, every other row on the server is deleted (atomic). An empty `data` array wipes the remote table.
Strict validation (400 with `{"error":"<message>"}`): unknown top-level key (only `version`,`data` allowed), unknown row field, missing/null required field, enum mismatch, duplicate `id` in payload, JSON type mismatch, `invalid_body`.

**GET /backup/{table}** response 200: `{"version":"6","data":[ {row}, ... ]}`.

### 1.3 Row shapes (snake_case; `?` = nullable/optional; R = required by server)
- `vehicles`: `id` string R (UUID, varchar 36), `plate_number` string R, `brand` R, `model` R, `year` int R, `fuel_type` R enum `PETROL|DIESEL` (server rejects other values; app enum has only these two; electric/hybrid strings in strings.xml are unused leftovers), `fuel_unit` R enum `LITERS`, `purchase_date` int? (epoch-day), `purchase_odometer` int64?, `color` string R (default `#4CAF50`).
- `vehicle_refuels`: `id` R, `vehicle_id` R, `date` int R (epoch-day), `unit_price` double R, `liters` double R, `total_price` double R, `tank_status` int? (0-100), `place` string?, `odometer` int64?.
- `vehicle_service_types`: `id` R, `icon` string R, `label` string R.
- `vehicle_services`: `id` R, `vehicle_id` R, `vehicle_service_type_id` R, `date` int R (epoch-day), `amount` double R, `place` string?, `notes` string?, `odometer` int64?.
- `vehicle_service_reminders`: `id` R, `vehicle_id` R, `vehicle_service_type_id` R, `every` int R (km).
Dart serialization must emit EXACTLY these keys (no extras: server uses `DisallowUnknownFields`). Nullable fields: send `null` or omit (both accepted for non-required; Gson omits nulls by default, so the app OMITS null fields - prefer omitting). Cross-check column names with doc 01 (DB).

### 1.4 Status codes and errors
| Code | Meaning | App message |
|---|---|---|
| 200/201 | ok | - |
| 400 | validation | generic server error `Errore server: 400` (body ignored) |
| 401 | bad/missing API key (protected routes) | `Errore server: 401` |
| 409 | schema version mismatch, body `{"error":"version_mismatch","expected":"6","received":"x"}` | `error_backup_version_mismatch` ("Versione payload non compatibile con il server") |
| 500 | `{"error":"internal_error"}` | `Errore server: 500` |
| 2xx with empty body | - | `error_backup_empty_response` |
| network/IO exception (timeout, DNS, refused) | - | exception `message`; fallback `error_unknown` ("Errore sconosciuto") |
Rule in `ensureSuccess`: not successful -> 409 gets the mismatch message, any other code -> `error_backup_server` with the code. Cancellation exceptions must propagate (`runCatchingCancellable`); in Dart this is not an issue (but guard against use after dispose).
Note: ping failures in backup/restore flows use `err.message ?: "Server non raggiungibile"` (hardcoded Italian fallback; localize it as a new key `errorServerUnreachable` in Flutter).

### 1.5 Backup sequence (`BackupRepository.backup`)
1. Ping (done by ViewModel before, step PING).
2. For each table IN THIS ORDER, read all local rows and POST them (one request per table, whole table in one body):
   1. `backup/vehicles`
   2. `backup/vehicle_refuels`
   3. `backup/vehicle_services`
   4. `backup/vehicle_service_types`
   5. `backup/vehicle_service_reminders`
3. Result `upsertedCount` = sum of the five `upserted_count` values (shown as "N record aggiornati"). `deleted_count` is ignored.
4. Sequential, fail-fast: first error aborts; earlier tables stay already replaced on the server (no rollback, not atomic across tables).
5. After success the VM reloads dashboard stats.

### 1.6 Restore sequence (`BackupRepository.restore`)
1. Ping (VM step PING).
2. Download ALL five tables FIRST (before touching local DB), order: vehicles, vehicle_refuels, vehicle_services, vehicle_service_types, vehicle_service_reminders (GET with `?version=6`). Any failure aborts with local data untouched.
3. Single DB transaction (all-or-nothing):
   1. delete all `vehicle_service_reminders`
   2. delete all `vehicle_services`
   3. delete all `vehicle_refuels`
   4. delete all `vehicles`
   5. delete all `vehicle_service_types`
   6. insert types, vehicles, refuels, services, reminders (this order: parents before children; no FK constraints at DB level anyway).
4. Return count = total rows imported (sum of five list sizes). Insert uses the DAO's conflict strategy (check doc 01; effectively replace).
5. Epoch-day ints are converted back to `LocalDate` on import. Missing optional fields -> null.
6. Local data is NOT merged; this is destructive and irreversible (hence the confirm dialog).

### 1.7 State machines (SettingsViewModel)
`AppSettings` flow is the source for url/apiKey (read at call time). All operations are no-ops if `backupAgentUrl` is blank.

**PingState**: `Idle` | `Loading` | `Success(timestamp)` | `Error(message)`.
- Idle -> Loading on `pingBackupAgent()` (also sets DashboardStats to Idle).
- Loading -> Success(timestamp) -> then automatically `loadDashboardStats()`; Loading -> Error(message).
- Any state -> Idle on: `resetPingState()`, URL changed, API key changed.
- UI: Idle shows "Ping non ancora eseguito"; Success "OK - <timestamp>"; Error "Errore: <msg>". Button disabled while Loading or inputs invalid (shows spinner).

**DashboardStatsState**: `Idle` | `Loading` | `Success(data)` | `Error(message)`.
- `loadDashboardStats()`: Idle/any -> Loading -> Success|Error. Triggered after ping success, after backup success, and by the refresh icon (enabled when inputs valid and not Loading).
- Reset to Idle on URL change, key change, and start of ping. Tiles show stale/greyed values unless state is Success. Error text: "Errore statistiche: %s".

**BackupState**: `Idle` | `Progress(steps, isFinished)`; steps keys `PING`, `UPLOAD`; each step status `Running | Success | Error(message)` with optional `detail` (record count as string).
- Start: Progress([PING Running], false).
- Ping ok: Progress([PING Success, UPLOAD Running], false). Ping fail: Progress([PING Error(msg)], true) (finished).
- Upload ok: Progress([PING Success, UPLOAD Success(detail=count)], true) + reload dashboard stats. Upload fail: Progress([PING Success, UPLOAD Error(msg)], true).
- Back to Idle only via `resetBackupState()` (OK button of the dialog; also on URL/key change).
- Button "Esegui backup" disabled while Progress.

**RestoreState**: identical, keys `PING`, `IMPORT`; `Idle`/`Progress`. Reset also on key change (NOT on URL change - note the asymmetry: `setBackupAgentUrl` resets ping, backup, stats; `setBackupApiKey` resets ping, backup, restore, stats). Flutter: reset all four on both for sanity (harmless improvement) or replicate; record the choice. After a successful restore the app does NOT reload stats.

**StepProgressDialog behavior**: modal, not dismissible by back/outside tap, scrollable list of step rows (spinner for Running, check for Success, error icon+message for Error, optional detail text); the single OK button is enabled only when `isFinished`, and calls the reset. Titles: "Backup" / "Ripristina dati". Step labels: ping = "Verifica connessione al server"; upload = "Caricamento dati" (detail "%d record aggiornati"); import = "Download e importazione dati" (detail "%d record importati").
**RestoreConfirmDialog**: title "Ripristina dati", message warns all local data deleted and replaced, irreversible; buttons: confirm "Ripristina dati", cancel (`action_cancel`). Confirm closes the dialog then calls `performRestore()`.
**SeedConfirmDialog**: hidden: tapping the Settings title 5 times (counter reset after the 5th) opens "Reset dati demo" dialog: deletes all data and inserts demo data (`seedDatabase`, on IO thread); confirm label "Reimposta". Seeder is the domain agents' scope; here only the gesture + dialog.

### 1.8 Form validation (BackupSection)
- URL valid iff non-blank, starts with `http://` or `https://`, and matches `Patterns.WEB_URL` (so `http://192.168.1.10:3000` and hostnames OK). Error text "URL non valido (deve iniziare con http:// o https://)". Dart: `Uri.tryParse` + scheme in {http,https} + non-empty host.
- API key field enabled only when URL valid; error "API key richiesta" when blank. Both fields have a clear (X) icon. `inputsValid = urlValid && apiKey.isNotBlank()` gates ping, stats, backup, restore buttons.
- Values persisted on change (each edit calls `setBackupAgentUrl`/`setBackupApiKey`, which also resets states). Consider trimming whitespace (the Kotlin code does not).
- The API key is stored in plain DataStore. Flutter: prefer `flutter_secure_storage` for the key (optional, note it).

---------------------------------------------------------------------------------------------------
## 2. Settings

DataStore Preferences file `app_settings` (all values stored as String):
| Key | Type | Default | Values |
|---|---|---|---|
| `locale_key` | String | `""` (empty = follow system) | `"it"`, `"en"`; on first launch VM writes `"it"` if device language is `it`, else `"en"` (so effectively never empty after first run) |
| `theme_mode_key` | String | `SYSTEM` | enum name `SYSTEM|LIGHT|DARK`; unknown/missing -> SYSTEM |
| `backup_agent_url_key` | String | `""` | |
| `backup_api_key_key` | String | `""` | |
`AppSettings(locale="", themeMode=SYSTEM, backupAgentUrl="", backupApiKey="")` is the snapshot exposed as a StateFlow (initial value before DataStore loads = defaults).
Flutter: use the same four logical keys (reuse names for clarity). No migration needed from Android (fresh install).

- **Theme**: `ThemeMode` -> `darkTheme` = system brightness / false / true. Settings UI: segmented/radio with labels Sistema/Chiaro/Scuro (`theme_mode_*`). Material 3, Android uses dynamic color; Flutter: `dynamic_color` package optional, else seed color. Maps to Flutter `ThemeMode.system/light/dark`.
- **Locale switching**: language dropdown with `[("it","Italiano"),("en","English")]` (names are NOT translated - native names). Selecting calls `setLocale(tag)` -> persisted; `MainActivity` observes `settings.locale` and sets `LocaleManager.applicationLocales` (per-app language, runtime switch, Activity recreation, no process restart). Empty -> empty LocaleList (follow system). `locales_config.xml` declares `it`, `en`. Flutter: `MaterialApp.locale = Locale(settings.locale)` (null when empty) -> instant rebuild, no restart.
- **Default language**: Italian. `res/values/strings.xml` is the Italian default; `res/values-en/` is English. App fallback when device language is neither -> Italian resources would be used by Android, BUT the VM explicitly stores `en` for non-Italian devices on first launch. Replicate: default locale on first run = `it` if system language is `it` else `en`.
- **Fixed formats** (NOT localized, NOT configurable): currency symbol `€` (`CURRENCY_SYMBOL`), date `dd/MM/yyyy`, distance `km`, fuel unit liters `L`. Decimal input: format always with `Locale.US` (dot), parse accepting `,` or `.`. Month names (reports) are localized with the current locale. Unused strings suggest future fuel-unit options (gallons, kWh) - ignore.
- Settings screen other items: language section, theme section, backup section, version footer `settings_version` = "Versione %1$s (schema %2$d)" using app version name (`package_info_plus`) and schema version, hidden seed gesture. (Fuel-unit section strings exist but no UI uses them except as unused resources; verify in UI doc.)

---------------------------------------------------------------------------------------------------
## 3. Localization

- Languages: Italian (default, `values/`) and English (`values-en/`). 225 `<string>` entries in each, IDENTICAL key sets (verified by diff). 0 `<plurals>`, 0 `<string-array>`, no `translatable="false"`. Debug variant overrides only `app_name` = "My Vehicles DEBUG" (both locales): handle via Flutter flavors or ignore.
- Naming: snake_case with prefix groups (`nav_`, `settings_`, `error_`, `dialog_`, `action_`, `label_`, `cd_` = content description, `unit_`, `reports_`, `theme_mode_`, `fuel_type_`, `reminder_`, `vehicle_`).
- Format args (about 30 strings): positional `%1$s`, `%2$d`, `%3$s` and some unpositioned `%s`/`%d` (e.g. `reminder_every_km` "Ogni %d km", `settings_backup_ping_ok` "OK - %s"); one literal percent `%%` (`cd_tank_status`: "Livello serbatoio: %1$d%%"). Escapes: `\'` apostrophes (5 strings) -> plain `'` in ARB (note: in ICU MessageFormat a single quote is an escape char; use `''`? In Flutter gen-l10n an apostrophe must be written as `''` only when `use-escaping: true` is set; default is off, so plain `'` is fine. Do NOT enable use-escaping).
- Skip the `car_*` strings (Android Auto is out of scope).

### 3.1 Recommendation: convert to ARB + `flutter gen-l10n`
Files: `lib/l10n/app_it.arb` (template, default), `lib/l10n/app_en.arb`; `l10n.yaml`:
```yaml
arb-dir: lib/l10n
template-arb-file: app_it.arb
output-localization-file: app_localizations.dart
nullable-getter: false
```
`pubspec.yaml`: `flutter: generate: true`, deps `flutter_localizations` (sdk: flutter), `intl`. `supportedLocales: AppLocalizations.supportedLocales` (it, en).
Conversion rules (script approach, run once, e.g. Python in the scratchpad or `tool/xml_to_arb.py`, parse with `xml.etree.ElementTree`):
1. Key: snake_case -> lowerCamelCase (`settings_backup_ping_ok` -> `settingsBackupPingOk`). Check collisions and Dart keywords/reserved names (e.g. keys like `label_model` -> `labelModel` fine; a key named `action_ok` -> `actionOk`).
2. Value: unescape `\'` -> `'`, `\"` -> `"`, `\n` stays `\n` (JSON-escaped), `&amp;` etc. XML-unescaped by the parser, `%%` -> `%`.
3. Placeholders: for each `%N$s|d|f` (or bare `%s|%d`, assigned N in order of appearance) generate `{argN}`; naming should be semantic where known (use a small manual table: `settings_backup_ok` -> `{count}`, `settings_version` -> `{version}`,`{schema}`, `vehicle_label` -> `{brand}`,`{model}`, `unit_km` -> `{value}`...) otherwise `{arg1}`, `{arg2}`.
4. Metadata block per key in the template ARB (it): `"@key": {"placeholders": {"count": {"type": "int"}}}` with type `int` for `%d`, `String` for `%s`, `double` for `%f` (add `"format"` if useful). `app_en.arb` needs only keys + values (+`@@locale`).
5. Write both files with `@@locale`: `it`/`en`, keys sorted as in source, 2-space JSON, UTF-8 (keep accents, `€`, `·`, `…`, `—`).
6. Validation script: key sets equal in both ARBs; same placeholder set per key in both languages; count == 225; no `%` leftovers except literal `%`.
7. Keys that are really data/not UI strings must be reviewed manually (`vehicle_stat_value` = ": %1$s" etc. - concatenation fragments; consider rebuilding as full sentences or keep).
8. Usage: `AppLocalizations.of(context).settingsBackupPingOk(ts)`; add an extension `context.l10n` for brevity. For strings produced outside widgets (ViewModel error messages) return error CODES/typed errors (e.g. `BackupError.versionMismatch`, `.server(code)`, `.emptyResponse`, `.unreachable`, `.unknown(msg)`) and map to text in the UI layer, instead of passing `Context` to the repository like the Kotlin code does.
9. Plurals: none today; keep ICU `{n, plural, ...}` in mind for "record aggiornati/importati" (1 record) as an optional improvement.

---------------------------------------------------------------------------------------------------
## 4. Flutter mapping

| Concern | Package |
|---|---|
| HTTP | `http` (simple, easily mocked with `http/testing.dart` `MockClient`); `dio` only if interceptors needed |
| Settings persistence | `shared_preferences` (4 string keys); `SharedPreferencesAsync`/cached instance; optional `flutter_secure_storage` for API key |
| State | Whatever the architecture doc picks (ChangeNotifier/Riverpod/Bloc); model PingState/BackupState/RestoreState/DashboardStatsState as sealed classes |
| i18n | `flutter_localizations`, `intl`, `gen-l10n` |
| Version | `package_info_plus` (`version`; Android `versionName`) |
| Tests | `flutter_test`, `http` MockClient, `shared_preferences` `setMockInitialValues`, `mocktail` |
| Dynamic color (optional) | `dynamic_color` |

Cleartext HTTP (self-hosted LAN):
- Android: `android/app/src/main/AndroidManifest.xml` add `<uses-permission android:name="android.permission.INTERNET"/>` in main (the debug manifest has it by default, release does NOT -> must add) and `android:usesCleartextTraffic="true"` OR `android:networkSecurityConfig="@xml/network_security_config"` with `res/xml/network_security_config.xml` containing `<base-config cleartextTrafficPermitted="true"/>` (copy the original). Preferred: network security config (same as Kotlin app).
- iOS: `ios/Runner/Info.plist` add `NSAppTransportSecurity` -> `NSAllowsArbitraryLoads` = true (or `NSAllowsLocalNetworking` = true, which covers LAN IPs and .local but not public HTTP hosts; use ArbitraryLoads for parity) and `NSLocalNetworkUsageDescription` string (iOS 14+ local network prompt).
- macOS (if desktop target is used): `com.apple.security.network.client` entitlement in `DebugProfile.entitlements` and `Release.entitlements`.
- Android per-app language: add `android/app/src/main/res/xml/locales_config.xml` (it, en) + `android:localeConfig` in manifest (optional; Flutter in-app locale override is enough).

Suggested file layout (align with architecture doc):
`lib/data/remote/backup_api.dart` (low-level client + DTOs), `lib/data/repositories/backup_repository.dart`, `lib/data/settings/settings_store.dart`, `lib/domain/settings/app_settings.dart`, `lib/ui/settings/...`, `lib/l10n/`.

---------------------------------------------------------------------------------------------------
## 5. Implementation steps (build order)

- [x] Step 3.1 Add deps `http`, `shared_preferences`, `package_info_plus`, `flutter_localizations`, `intl`; dev deps `mocktail`. Enable `flutter: generate: true`. Verify `flutter pub get` and `flutter analyze` clean.
- [x] Step 3.2 Write `tool/xml_to_arb.py` (in a tools dir, not lib/) per section 3.1; run it against the Kotlin `values/strings.xml` and `values-en/strings.xml`; commit `lib/l10n/app_it.arb`, `app_en.arb`, `l10n.yaml`. Verify: 225 keys each, equal key and placeholder sets, `flutter gen-l10n` succeeds. Done: 198 keys each (225 minus the 13 `car_*` and the 14 attachment keys: `attachment*` plus the 4 `cd_*attachment*`, out of v1 scope), 28 with placeholders; gen-l10n writes into `lib/l10n` (no synthetic package). Use `appLocalizationsDelegates` / `appSupportedLocales` from `lib/ui/core/l10n/l10n.dart`, not the generated lists (deprecated non-`material_ui` delegates; English-first order).
- [x] Step 3.3 Test: a Dart test that loads both ARBs and asserts identical keys/placeholders; widget test that pumps `MaterialApp` with `AppLocalizations.delegate` for `it` and `en` and checks `settingsBackupPingOk('x')` formats, and `cdTankStatus(50)` renders `50%`.
- [x] Step 3.4 Implement `AppSettings` (locale, themeMode, backupAgentUrl, backupApiKey) + `ThemeMode` enum (SYSTEM/LIGHT/DARK) and `SettingsStore` over shared_preferences with keys `locale_key`, `theme_mode_key`, `backup_agent_url_key`, `backup_api_key_key`, change stream. Tests: defaults, unknown theme string -> SYSTEM, round trip, first-launch locale rule (`it` system -> `it`, else `en`).
- [x] Step 3.5 Wire locale + theme in `MaterialApp` (`locale`, `supportedLocales`, `localizationsDelegates`, `themeMode`) from the settings stream; empty locale -> null. Widget test: changing locale rebuilds texts without restart.
- [ ] Step 3.6 Fixed formatters (shared util with domain agent): `€`, `dd/MM/yyyy`, decimal format with dot / parse accepting comma. Unit tests. (Coordinate to avoid duplicating.)
- [x] Step 3.7 `isValidBackupUrl(String)` helper + tests: blank, `ftp://x`, `http://`, `192.168.1.10:3000` (no scheme -> invalid), `http://192.168.1.10:3000`, `https://host.example/path`. Done: `lib/domain/backup_url.dart` (trims; `Uri.tryParse`, scheme http/https, non-empty host), `test/domain/backup_url_test.dart`.
- [x] Step 3.8 DTOs: `PingResponse`, `DashboardStats` (snake_case keys), `TableUploadResult(upserted_count, deleted_count default 0)`, error types (`BackupException` sealed: versionMismatch, server(code), emptyResponse, unreachable, unknown). Unit tests on `fromJson`. Done: `lib/data/services/backup/backup_api_models.dart` (`PingResponse`, `DashboardStatsResponse`, `TableUploadResult`, `TableDownload`; invalid shapes throw `FormatException`); errors reuse the sealed `BackupError` of `lib/domain/models/backup_error.dart` ("unknown" = any other `Exception`).
- [x] Step 3.9 `BackupApi` over `http.Client`: base URL normalization (trailing `/`), `x-api-key` header on all calls, `ping`, `dashboardStats`, `postTable(path, rows)` (body `{"version":"6","data":[...]}`), `getTable(path)` (`?version=6`), timeouts (10s or documented), status mapping (409 -> versionMismatch, other non-2xx -> server(code), empty body -> emptyResponse, SocketException/TimeoutException -> unreachable). Tests with `MockClient`: asserts URL, query, header, body, each status code, 201 for POST. Done: `lib/data/services/backup/backup_api.dart` over an injected `http.Client` (provided and closed in `lib/config/dependencies.dart`). Portable error mapping, no `dart:io`: `http.ClientException` (what every `http` client throws for socket/DNS/TLS failures) → `BackupUnreachable(message)`, no answer in time → `BackupUnreachable()`. Timeout: one 30 s limit per call (portable clients have no per-phase timeouts; long enough for a whole table), the request is aborted on expiry. Bodies are decoded as UTF-8 whatever the charset header; a 2xx `null` body is an empty response.
- [ ] Step 3.10 Row mappers (coordinate with DB doc 01): entity <-> snake_case JSON, LocalDate <-> epoch-day int, omit null optionals, enum names `PETROL/DIESEL/LITERS`. Golden tests: exact key set per table equals section 1.3 (guards against unknown-field 400s).
- [x] Step 3.11 `BackupRepository.backup`: five POSTs in the documented order, sum `upserted_count`, fail-fast. Tests: order of requests, sum, abort on second table failure, empty table sends `[]`. Done: `lib/data/repositories/backup_repository_remote.dart`; the local tables are read as one snapshot (`BackupStore.readAll`) before the uploads.
- [x] Step 3.12 `BackupRepository.restore`: download five tables first, then ONE DB transaction with the delete order and insert order from 1.6; count returned. Tests (in-memory DB): server failure leaves local data intact; success replaces data; DB failure mid-way rolls back. Done: same repository, via `BackupStore.restoreAll`; an invalid remote row also fails before any change.
- [x] Step 3.13 State classes + `SettingsController` (ping, dashboard, backup, restore) with exact transitions of 1.7, incl. reset-on-edit rules, blank-URL no-op, auto stats reload after ping/backup success. Tests: transition sequences for ping ok/fail, backup ping-fail/upload-fail/success (steps + isFinished), restore, resets on URL/key change. Done in `SettingsViewModel` (Step 4.16); phase 5 added the missing tests (ping resets loaded stats, stats loading, restore ping/import failures, key edit resets backup/restore, blank-URL no-ops). D4 default kept: URL and key edits reset all four states.
- [x] Step 3.14 Settings screen UI: language dropdown (Italiano/English), theme selector, backup section (URL + key fields with clear icons, validation errors, test-connection button with spinner, status line, stats tiles with reload, backup and restore buttons, disabled rules), version footer from `package_info_plus` + schema version. Widget tests for enabled/disabled combinations and error texts. Done in `docs/04-ui.md` Step 4.16. The state machines of Step 3.13 already live in `SettingsViewModel` (tested with a fake `BackupRepository`); phase 5 implements `lib/data/repositories/backup_repository.dart` (contract in its doc comment) and swaps the `BackupRepositoryUnavailable` provider in `lib/config/dependencies.dart`.
- [x] Step 3.15 Dialogs: `StepProgressDialog` (non-dismissible, OK enabled only when finished), `RestoreConfirmDialog`, `SeedConfirmDialog` + 5-tap title gesture (counter reset). Widget tests: back button doesn't dismiss, OK disabled while running, 5 taps opens seed dialog, 4 taps doesn't. Done in `docs/04-ui.md` Step 4.7 (`lib/ui/core/widgets/*_dialog.dart`, `SecretTapDetector`, model `lib/ui/core/step_progress.dart`); the tap gesture is wired into the Settings title in Step 4.16.
- [ ] Step 3.16 Platform config: Android INTERNET permission + cleartext network security config; iOS ATS + local network usage description; (optional) Android `locales_config.xml`. Verify with a manual run against the reference server (`docker compose up` in the backup-agent repo, set `API_KEY`): ping, backup, stats, wipe local, restore.
- [x] Step 3.17 End-to-end check (manual or integration test with a local fake `HttpServer`): backup -> modify -> restore returns original data; version mismatch (change `kBackupSchemaVersion`) shows the 409 message; wrong key shows "Errore server: 401".
