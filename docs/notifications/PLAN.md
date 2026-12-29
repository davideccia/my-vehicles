# Local notifications for overdue service reminders — plan

Temporary feature doc: delete `docs/notifications/` when the feature is done.
Branch: `feat/reminder-notifications`. Read `AGENTS.md` first; every rule there applies
(layers, `material_ui`, portability, `Result`, `Command`, Italian template ARB, tests mirror `lib/`).

## Behaviour (decided with the user, do not change)

- **No background work.** The app pre-schedules local notifications with
  `flutter_local_notifications` `zonedSchedule`. It recomputes the whole plan whenever the
  inputs change (vehicles, refuel/service odometer maxima, last services, reminders, service
  types, settings), on app start and on app resume (covers day change and timezone change).
  This works because km only change through the app and time due dates are known in advance.
- **One notification per reminder**, only for **overdue** reminders (not "due soon").
- **Daily at 10:00 device local time**, repeating every day (`matchDateTimeComponents:
  DateTimeComponents.time`) until the reminder is no longer overdue (the app reschedules
  and cancels it when a service is recorded, the reminder is edited or deleted).
- **First fire = the next 10:00 slot, never immediately**: for a reminder already overdue
  (km or time) at the next slot (today 10:00 if still ahead, else tomorrow 10:00) the daily
  repeat starts there. A daily repeat cannot start on a later date (Android moves it to the
  next matching time, iOS/macOS keep only the time), so a time threshold due on a later day
  gets **7 one-shot notifications** at 10:00 of its due day and the 6 following days (ids
  `notificationIdFor('<reminderId>#<offset>')`); the next re-plan after the due day replaces
  them with the daily one. A reminder with both thresholds fires from whichever comes first.
  iOS/macOS keep at most 64 pending requests (Android capped at 400): daily ones first, then
  one-shots by date. The permission is also checked once at start (Android restarts the app
  when it is revoked).
- **Text has no day counters** (a repeating notification's text is fixed):
  - title: `‹service type name› scaduto` / `‹service type name› overdue`
  - body: `‹Brand Model› ‹PLATE›: ` + `superato di 1.200 km` and/or `scaduto il 12/12/2026`
    (EN: `1,200 km over` / `due on 12/12/2026`). Use the km part when the km threshold is
    overdue at plan time, the date part when the time threshold is (or will be) overdue at
    the first slot; both joined when both apply. Dates `dd/MM/yyyy`, km with the locale
    grouping (`context.formatters` logic, without a context).
  - Language: the app's stored locale (`AppSettings.locale`, `it` default).
- **Android grouping**: every notification shares one `groupKey`; Android bundles them.
- **Tap** opens `Routes.serviceReminders` filtered on the reminder's vehicle:
  `/services/reminders?vehicle=<vehicleId>` (new query parameter, filter still editable).
  Works both when the app is running and when the tap launches it.
- **Settings**: a "Notifiche" section after "Tema" with one switch, **off by default**,
  shown only where notifications are supported. Turning it on requests the OS permission;
  if denied, the switch stays off and a snackbar points to the system settings. On resume,
  if the preference is on but the permission was revoked, the preference is turned off and
  every notification is cancelled. Turning it off cancels every notification.
- **Android**: one channel, id `overdue_reminders`, name "Promemoria scaduti" /
  "Overdue reminders", default importance. `AndroidScheduleMode.inexactAllowWhileIdle`
  (no exact-alarm permission). Boot/package-replaced receivers so schedules survive reboot.
  Small icon derived from `android/app/src/main/res/drawable/ic_launcher_monochrome.xml`
  (brand symbol, white on transparent, 24dp).
- **Platforms**: Android implemented and verified. iOS and macOS configured (permission,
  plugin registration, `UNUserNotificationCenter` delegate as the plugin README says) but
  unverified, like the rest of iOS/desktop. Web, Linux, Windows: a no-op implementation and
  the settings section is hidden (`isSupported == false`).

## Facts already checked

- `flutter_local_notifications` 23.2.0 (sdk ^3.12, flutter >= 3.44), `timezone` 0.11.2,
  `flutter_timezone` 5.1.1: none imports `flutter/material.dart` or `cupertino.dart`.
  Local Flutter 3.50.1, Dart `^3.14.0` (the repo uses primary constructors:
  `class const Foo({required final int x})`).
- `flutter_local_notifications` needs on Android: core library desugaring
  (`isCoreLibraryDesugaringEnabled = true` + `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")`)
  and **compileSdk 37** (`android/app/build.gradle.kts` currently `maxOf(flutter.compileSdkVersion, 36)`).
  minSdk is 35 so `POST_NOTIFICATIONS` is always a runtime permission. Receivers:
  `ScheduledNotificationReceiver`, `ScheduledNotificationBootReceiver` (BOOT_COMPLETED,
  MY_PACKAGE_REPLACED, QUICKBOOT_POWERON) + `RECEIVE_BOOT_COMPLETED`. Follow the package
  README in the pub cache for the exact manifest XML.
- Linux: no scheduled notifications; web: none scheduled; Windows: no daily repeat. Hence no-op there.
- Reminder status: `lib/domain/reminder_progress.dart` (`ReminderTracker.progressFor`,
  `KmProgress.overdueByKm`, `TimeProgress.dueDate` / `isOverdue`). Pure Dart.
- Reminder ids are UUID v4 strings; notification ids must be 32-bit ints.
- `VehicleServiceReminderRepository` has only `watchPage`; the DAO already has `watchAll({vehicleId})`.
- Settings: `SettingsService` stores String values only and `save` asserts the key is in `keys`.
  `AppSettings` (`lib/domain/models/app_settings.dart`) is mapped by `SettingsRepositoryLocal`.
- `RemindersViewModel` already filters by vehicle (`onVehicleFilterChanged`) and re-reads
  "today" with `AppLifecycleListener(onResume: ...)`.

## Design and file ownership

### Phase 1a — domain (agent `domain`)
- `lib/domain/reminder_notifications.dart` (pure Dart, no Flutter):
  - `int notificationIdFor(String reminderId)`: stable, deterministic 31-bit positive int
    (e.g. FNV-1a 32 over the UTF-8 bytes, masked to `0x7fffffff`). Document collision odds.
  - `class const PlannedReminderNotification({...})`: `notificationId`, `reminderId`,
    `vehicleId`, `vehicleBrand`, `vehicleModel`, `vehiclePlate`, `serviceTypeName`,
    `int? overdueByKm` (set when the km threshold is overdue at plan time),
    `DateTime? dueDate` (UTC date; set when the time threshold is overdue at the first slot),
    `int firstDay` (epoch day of the first 10:00 slot before the "past slot" bump: `today`
    when already overdue, else the time due day). `==`/`hashCode`/`toString`.
  - `List<PlannedReminderNotification> planReminderNotifications({required ReminderTracker tracker,
    required Iterable<VehicleServiceReminder> reminders, required Iterable<Vehicle> vehicles,
    required Iterable<VehicleServiceType> serviceTypes})`: one entry per reminder that is
    overdue now or whose time threshold has a future due day; km-only reminders not yet
    overdue produce nothing. Skip reminders whose vehicle or service type is missing.
    Sorted by `firstDay`, then plate, then service type name.
- `VehicleServiceReminderRepository.watchAll()` (interface + local impl over the DAO's `watchAll()`).
  Update the fakes in `test/` that implement the interface.
- Tests: `test/domain/reminder_notifications_test.dart` (TDD: km overdue, time overdue,
  time future, both, neither, missing vehicle/type, id stability and range),
  repository test for `watchAll`.

### Phase 1b — platform + data service (agent `platform`)
- `pubspec.yaml`: `flutter_local_notifications`, `timezone`, `flutter_timezone`.
- Android: compileSdk 37, desugaring, manifest permissions + receivers, small icon drawable
  `ic_stat_notification`. iOS/macOS: setup from the README (no Podfile: SPM).
- `lib/data/services/notifications/notification_service.dart`: abstract
  `NotificationService` + a no-op impl + `notification_service_local.dart` over the plugin,
  picked by a factory using `kIsWeb` / `defaultTargetPlatform`
  (Android, iOS, macOS → plugin; else no-op). API (adjust names if needed, keep the shape):
  - `bool get isSupported`
  - `Future<void> initialize()` — plugin init, channel, timezone (`flutter_timezone` →
    `tz.setLocalLocation`); idempotent; re-reads the timezone when called again.
  - `Future<bool> requestPermission()` / `Future<bool> hasPermission()`
  - `Future<Set<int>> pendingIds()`
  - `Future<void> scheduleDaily({required int id, required String title, required String body,
    required String payload, required DateTime firstSlotLocal})` — `zonedSchedule` at
    `firstSlotLocal` as a `TZDateTime` in `tz.local`, daily repeat, inexactAllowWhileIdle,
    channel + groupKey + small icon.
  - `Future<void> cancel(int id)` / `Future<void> cancelAll()`
  - `Stream<String> get taps` (payloads of taps while running) and
    `Future<String?> launchPayload()` (`getNotificationAppLaunchDetails`).
- Unit tests for the pure parts (slot computation, factory choice) where testable without the plugin.

### Phase 2 — scheduler (agent `scheduler`)
- `AppSettings.notificationsEnabled` (bool, default false), stored by `SettingsService` under
  `notifications_enabled_key` as `'true'`/`'false'`; `SettingsRepository.setNotificationsEnabled(bool)`.
- `lib/data/repositories/reminder_notification_repository.dart` (+ `_local.dart`) over
  `NotificationService`: `isSupported`, `initialize`, `requestPermission`, `hasPermission`,
  `Future<Result<void>> apply(List<PlannedReminderNotification> plan, {required String locale})`,
  `cancelAll`, `taps`, `launchPayload`. `apply` formats title/body with
  `lookupAppLocalizations(Locale(locale))` (new ARB keys, see phase 3 — the scheduler agent
  adds the notification text keys to both ARB files and regenerates), computes each first
  slot as 10:00 local of `firstDay` bumped by whole days while not after now (inject a clock),
  schedules every planned id (same id overwrites) and cancels only pending/shown ids that are
  no longer planned (never `cancelAll` on a refresh, so shown notifications stay in the tray).
  Payload = `'${Routes.serviceReminders}?vehicle=<vehicleId>'` built without importing
  `lib/routing` (pass the path in or duplicate a constant; data must not import routing).
- `lib/domain/use_cases/reminder_notification_scheduler.dart`: takes the repositories
  (vehicle, refuel, service, service type, reminder, settings, reminder-notification) and
  `int Function() today`. `start()` subscribes to the streams, debounces (~300 ms), and on
  each change: if `!notificationsEnabled` → `cancelAll`; else build `ReminderTracker`, plan,
  `apply`. `refresh()` re-runs (resume). `dispose()` cancels subscriptions.
  `setEnabled(bool)`: on true request the permission, store true only if granted and return
  whether it was; on false store false. `checkPermissionOnResume()`: enabled but permission
  missing → store false + cancelAll.
- DI in `lib/config/dependencies.dart`; the scheduler is started at app start and its
  `refresh` + `checkPermissionOnResume` are called on resume by an app-level
  `AppLifecycleListener` owned by `AppViewModel` (`lib/ui/core/view_models/app_view_model.dart`)
  or a small app-level ViewModel — never from `lib/domain`.
- Tests with a fake `NotificationService` / fake repositories: plan applied on changes,
  disabled → cancelAll, revoked permission, stale ids cancelled, slot bump, localized text.

### Phase 3 — UI (agent `ui`)
- Settings: section "Notifiche"/"Notifications" after "Tema" (both layouts of
  `settings_screen.dart`), `SectionTitle` + switch + one-line explanation; hidden when
  `!isSupported`; snackbar when the permission is denied. `SettingsViewModel` command.
- Route: `/services/reminders?vehicle=<id>` → `RemindersViewModel` starts filtered on it.
- Taps: `main.dart`/router listens to `taps` and `go`es to the payload; `launchPayload`
  sets the initial location.
- l10n: settings strings in `app_it.arb` (template) and `app_en.arb`.
- Widget tests for the section, the route parameter and the tap navigation (fakes, no plugin).

### Phase 4 — review (agent `review`) and verification (main session)
- Review the branch against this plan and `AGENTS.md`.
- `flutter analyze`, `flutter test`, run on an Android emulator and see a notification fire.
- Update `AGENTS.md` (decision + conventions), README features, delete `docs/notifications/`.

## Done for every phase
`flutter analyze` clean, `flutter test` green (including `test/architecture_test.dart`),
`dart format` applied, docs comments in the repo's style, one commit per phase ending with
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Never push.
