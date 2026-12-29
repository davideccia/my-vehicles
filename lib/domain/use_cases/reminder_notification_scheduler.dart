import 'dart:async';
import 'dart:developer' as developer;

import '../../data/repositories/reminder_notification_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/vehicle_refuel_repository.dart';
import '../../data/repositories/vehicle_repository.dart';
import '../../data/repositories/vehicle_service_reminder_repository.dart';
import '../../data/repositories/vehicle_service_repository.dart';
import '../../data/repositories/vehicle_service_type_repository.dart';
import '../../utils/result.dart';
import '../epoch_day.dart';
import '../models/app_settings.dart';
import '../models/service_type_last_service.dart';
import '../models/vehicle.dart';
import '../models/vehicle_max_odometer.dart';
import '../models/vehicle_service_reminder.dart';
import '../models/vehicle_service_type.dart';
import '../reminder_notifications.dart';
import '../reminder_progress.dart';

/// The switch of the overdue reminder notifications, as the Settings
/// screen sees it.
abstract interface class ReminderNotificationToggle {
  /// Whether this platform can schedule daily notifications (the Settings
  /// switch is shown only then).
  bool get isSupported;

  /// Turns the notifications on or off, returning whether they are on.
  ///
  /// Turning them on asks the OS permission and stores the choice only
  /// when it is granted; otherwise nothing is stored and the value is
  /// `false`. Turning them off stores `false`, which cancels every
  /// notification. A failure to ask or to store is returned as an error.
  Future<Result<bool>> setEnabled(bool enabled);
}

/// Keeps the daily notifications of overdue reminders in step with the
/// data and the settings.
///
/// After [start] it follows every input of the plan (vehicles, refuel and
/// service odometers, last services, reminders, service types, settings)
/// and, once each has delivered its first value, re-plans a short
/// `debounce` after every change: with notifications on it applies
/// [planReminderNotifications] for the current time; with them off it
/// cancels every notification. Before the first plan it runs
/// [checkPermission] once, as Android restarts the app when the permission
/// is revoked, so no resume reports it. There is no background work: the
/// app calls [checkPermission] and [refresh] when it comes back to the
/// foreground, which covers a new day and a new time zone.
///
/// On a platform without scheduled notifications ([isSupported] `false`)
/// every member does nothing. Failures of the notification repository are
/// logged and retried on the next change.
class ReminderNotificationScheduler implements ReminderNotificationToggle {
  /// Creates the scheduler; nothing happens until [start].
  ///
  /// [clock] reads the device's local time, `DateTime.now` when omitted.
  ReminderNotificationScheduler({
    required this._vehicleRepository,
    required this._refuelRepository,
    required this._serviceRepository,
    required this._serviceTypeRepository,
    required this._reminderRepository,
    required this._settingsRepository,
    required this._notificationRepository,
    DateTime Function()? clock,
    this._debounce = const Duration(milliseconds: 300),
  }) : _clock = clock ?? DateTime.now;

  final VehicleRepository _vehicleRepository;
  final VehicleRefuelRepository _refuelRepository;
  final VehicleServiceRepository _serviceRepository;
  final VehicleServiceTypeRepository _serviceTypeRepository;
  final VehicleServiceReminderRepository _reminderRepository;
  final SettingsRepository _settingsRepository;
  final ReminderNotificationRepository _notificationRepository;
  final DateTime Function() _clock;
  final Duration _debounce;

  final _subscriptions = <StreamSubscription<Object?>>[];
  Timer? _timer;
  Future<void>? _running;

  /// The [checkPermission] run by [start], awaited before every apply.
  Future<void>? _startCheck;
  bool _runAgain = false;
  bool _disposed = false;

  List<Vehicle>? _vehicles;
  List<VehicleMaxOdometer>? _maxRefuelOdometers;
  List<VehicleMaxOdometer>? _maxServiceOdometers;
  List<ServiceTypeLastService>? _lastServices;
  List<VehicleServiceReminder>? _reminders;
  List<VehicleServiceType>? _serviceTypes;
  AppSettings? _settings;

  /// The locale the channel was last initialized with; `null` to
  /// initialize again before the next apply.
  String? _initializedLocale;

  /// Whether every notification was cancelled since notifications were
  /// last turned off, so a change while off does not cancel again.
  ///
  /// `false` at first, so a start with notifications off cancels once:
  /// that also clears any left from before (e.g. a restored backup that
  /// turned them off).
  bool _clearedWhileOff = false;

  @override
  bool get isSupported => _notificationRepository.isSupported;

  /// Checks the permission and starts following the plan's inputs; call
  /// it once.
  void start() {
    if (!isSupported || _disposed || _subscriptions.isNotEmpty) return;
    _startCheck = checkPermission();
    _listen(_vehicleRepository.watchAll(), (v) => _vehicles = v);
    _listen(
      _refuelRepository.watchMaxOdometerByVehicle(),
      (m) => _maxRefuelOdometers = m,
    );
    _listen(
      _serviceRepository.watchMaxOdometerByVehicle(),
      (m) => _maxServiceOdometers = m,
    );
    _listen(
      _serviceRepository.watchLastServiceByVehicleAndType(),
      (s) => _lastServices = s,
    );
    _listen(_reminderRepository.watchAll(), (r) => _reminders = r);
    _listen(_serviceTypeRepository.watchAll(), (t) => _serviceTypes = t);
    _listen(_settingsRepository.watch(), (s) => _settings = s);
  }

  /// Re-plans now for the current day and re-reads the device time zone,
  /// e.g. when the app comes back to the foreground.
  void refresh() {
    if (!isSupported || _disposed) return;
    _initializedLocale = null;
    _schedule();
  }

  /// Turns the notifications on or off, returning whether they are on.
  ///
  /// Turning them on asks the OS permission and stores the choice only
  /// when it is granted; otherwise nothing is stored and the value is
  /// `false`. Turning them off stores `false`, which cancels every
  /// notification. On an unsupported platform it stores nothing and
  /// returns `false`. A failure to ask or to store is returned as an error.
  @override
  Future<Result<bool>> setEnabled(bool enabled) async {
    if (!isSupported) return const Result.ok(false);
    if (!enabled) {
      return switch (await _settingsRepository.setNotificationsEnabled(false)) {
        Ok() => const Result.ok(false),
        Error(:final error) => Result.error(error),
      };
    }
    // The channel must exist before Android shows the permission dialog.
    await _initialize(_settingsRepository.current.locale);
    switch (await _notificationRepository.requestPermission()) {
      case Ok(value: false):
        return const Result.ok(false);
      case Ok(value: true):
        break;
      case Error(:final error):
        return Result.error(error);
    }
    return switch (await _settingsRepository.setNotificationsEnabled(true)) {
      Ok() => const Result.ok(true),
      Error(:final error) => Result.error(error),
    };
  }

  /// Turns the notifications off, cancelling every one, when they are on
  /// but the OS permission was revoked meanwhile (e.g. from the system
  /// settings while the app was in the background or not running).
  Future<void> checkPermission() async {
    if (!isSupported || !_settingsRepository.current.notificationsEnabled) {
      return;
    }
    if (await _notificationRepository.hasPermission() case Ok(value: false)) {
      await _settingsRepository.setNotificationsEnabled(false);
      await _notificationRepository.cancelAll();
    }
  }

  /// Stops following the inputs; scheduled notifications stay.
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
  }

  /// Follows [stream], storing each value with [onData] and re-planning.
  void _listen<T>(Stream<T> stream, void Function(T) onData) =>
      _subscriptions.add(
        stream.listen(
          (value) {
            onData(value);
            _schedule();
          },
          onError: (Object error) =>
              _log('A plan input failed, keeping its last value', error),
        ),
      );

  /// Runs [_apply] after the debounce delay, coalescing bursts of changes.
  void _schedule() {
    _timer?.cancel();
    _timer = Timer(_debounce, _kick);
  }

  /// Starts an apply, or queues one more when one is running.
  void _kick() {
    if (_disposed) return;
    if (_running != null) {
      _runAgain = true;
      return;
    }
    _running = _drain();
  }

  Future<void> _drain() async {
    do {
      _runAgain = false;
      await _apply();
    } while (_runAgain && !_disposed);
    _running = null;
  }

  Future<void> _apply() async {
    await _startCheck;
    final (
      vehicles,
      maxRefuel,
      maxService,
      lastServices,
      reminders,
      types,
      settings,
    ) = (
      _vehicles,
      _maxRefuelOdometers,
      _maxServiceOdometers,
      _lastServices,
      _reminders,
      _serviceTypes,
      _settings,
    );
    if (vehicles == null ||
        maxRefuel == null ||
        maxService == null ||
        lastServices == null ||
        reminders == null ||
        types == null ||
        settings == null) {
      // A plan from partial data would cancel notifications still due.
      return;
    }

    // The settings stream may not have delivered yet what checkPermission
    // just stored.
    if (!settings.notificationsEnabled ||
        !_settingsRepository.current.notificationsEnabled) {
      if (_clearedWhileOff) return;
      if (await _notificationRepository.cancelAll() case Error(:final error)) {
        _log('Could not cancel the notifications', error);
        return;
      }
      _clearedWhileOff = true;
      return;
    }
    _clearedWhileOff = false;

    if (_initializedLocale != settings.locale &&
        !await _initialize(settings.locale)) {
      return;
    }
    final now = _clock();
    final plan = planReminderNotifications(
      tracker: ReminderTracker(
        maxRefuelOdometers: maxRefuel,
        maxServiceOdometers: maxService,
        lastServices: lastServices,
        vehicles: vehicles,
        today: toEpochDay(now),
      ),
      reminders: reminders,
      vehicles: vehicles,
      serviceTypes: types,
      nextSlotDay: nextSlotDayAfter(now),
    );
    final applied = await _notificationRepository.apply(
      plan,
      locale: settings.locale,
    );
    if (applied case Error(:final error)) {
      _log('Could not schedule the notifications', error);
    }
  }

  /// Initializes the notifications in [locale]; whether it succeeded.
  Future<bool> _initialize(String locale) async {
    switch (await _notificationRepository.initialize(locale: locale)) {
      case Ok():
        _initializedLocale = locale;
        return true;
      case Error(:final error):
        _log('Could not initialize the notifications', error);
        return false;
    }
  }

  static void _log(String message, Object error) => developer.log(
    message,
    name: 'ReminderNotificationScheduler',
    error: error,
  );
}
