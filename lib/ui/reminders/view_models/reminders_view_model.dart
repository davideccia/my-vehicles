import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener, ChangeNotifier;

import '../../../data/repositories/vehicle_refuel_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../../../data/repositories/vehicle_service_reminder_repository.dart';
import '../../../data/repositories/vehicle_service_repository.dart';
import '../../../data/repositories/vehicle_service_type_repository.dart';
import '../../../domain/epoch_day.dart';
import '../../../domain/models/service_type_last_service.dart';
import '../../../domain/models/vehicle_max_odometer.dart';
import '../../../domain/models/vehicle_service_reminder.dart';
import '../../../domain/models/vehicle_service_type.dart';
import '../../../domain/reminder_progress.dart';
import '../../../utils/command.dart';
import '../../core/view_models/paged_list.dart';
import '../../core/view_models/vehicle_filter.dart';

/// State and actions of the service reminders screen.
///
/// Holds the reminders of the selected vehicle (all vehicles when
/// [vehicleFilter] is null) a page at a time, the vehicles and service types
/// for labels, and the odometer and date data that drive each reminder's
/// [progressFor]. Everything is live: a new refuel or service updates the
/// progress without a reload.
///
/// Time thresholds are counted on [today], the device's local date. It is
/// read again when the app comes back to the foreground (and on
/// [refreshToday]): when the day has changed, the progress is recomputed
/// and listeners are notified. There is no timer, so an app left open in
/// the foreground across midnight catches up on its next resume.
///
/// It starts filtered on `initialVehicleFilter` when given (e.g. from a
/// notification's tap); an id no vehicle has falls back to every vehicle
/// once the vehicles arrive.
///
/// With [loadAllPages] it keeps loading pages until none are left, for
/// views that need the whole set (the Manutenzioni badge and supporting
/// pane; reminders are few).
class RemindersViewModel extends ChangeNotifier with VehicleFilter {
  /// Creates the ViewModel and subscribes to every stream it shows.
  RemindersViewModel({
    required this._reminderRepository,
    required VehicleRepository vehicleRepository,
    required VehicleServiceTypeRepository serviceTypeRepository,
    required VehicleRefuelRepository refuelRepository,
    required VehicleServiceRepository serviceRepository,
    int pageSize = 20,
    this.loadAllPages = false,
    String? initialVehicleFilter,
    int Function()? today,
  }) : _today = today ?? _localToday,
       _day = (today ?? _localToday)() {
    _lifecycle = AppLifecycleListener(onResume: refreshToday);
    add = Command1(_reminderRepository.add);
    edit = Command1(_reminderRepository.update);
    delete = Command1(_reminderRepository.delete);
    initVehicleFilter(initialVehicleFilter);
    _reminders = PagedList(
      watch: _watchReminders(initialVehicleFilter),
      onChanged: _onRemindersChanged,
      pageSize: pageSize,
    );
    _remindersReady = true;
    _subscriptions = [
      _listen(vehicleRepository.watchAll(), (v) {
        updateVehicles(v);
        _vehiclesLoading = false;
        _updateTracker();
      }),
      _listen(serviceTypeRepository.watchAll(), (t) {
        _serviceTypes = t;
        _typeById = Map.unmodifiable({for (final type in t) type.id: type});
        _serviceTypesLoading = false;
      }),
      _listen(refuelRepository.watchMaxOdometerByVehicle(), (m) {
        _maxRefuelOdometers = m;
        _updateTracker();
      }),
      _listen(serviceRepository.watchMaxOdometerByVehicle(), (m) {
        _maxServiceOdometers = m;
        _updateTracker();
      }),
      _listen(serviceRepository.watchLastServiceByVehicleAndType(), (s) {
        _lastServices = s;
        _updateTracker();
      }),
    ];
  }

  static int _localToday() => toEpochDay(DateTime.now());

  final VehicleServiceReminderRepository _reminderRepository;

  /// Reads the device's local date as an epoch day.
  final int Function() _today;

  /// The epoch day the progress is computed for.
  int _day;

  late final AppLifecycleListener _lifecycle;

  /// Whether every page is loaded, one after the other, instead of one
  /// page per [loadMore].
  final bool loadAllPages;

  late final PagedList<VehicleServiceReminder> _reminders;
  bool _remindersReady = false;
  late final List<StreamSubscription<Object?>> _subscriptions;

  List<VehicleMaxOdometer> _maxRefuelOdometers = const [];
  List<VehicleMaxOdometer> _maxServiceOdometers = const [];
  List<ServiceTypeLastService> _lastServices = const [];
  late ReminderTracker _tracker = _buildTracker();

  /// The reminders loaded so far for [vehicleFilter], live.
  List<VehicleServiceReminder> get reminders => _reminders.items;

  /// Whether the first page of the current filter hasn't arrived yet.
  bool get loading => _reminders.loading;

  /// Whether more reminders may exist past the loaded ones.
  bool get hasMore => _reminders.hasMore;

  Object? _streamError;

  /// The last stream error: of the reminders query first, else of the
  /// vehicles, service types or odometer streams, cleared by the next
  /// emission of any of them.
  Object? get error => _reminders.error ?? _streamError;

  bool _vehiclesLoading = true;

  /// Whether the vehicles haven't arrived yet, so an empty `allVehicles`
  /// doesn't mean "no vehicles".
  bool get vehiclesLoading => _vehiclesLoading;

  List<VehicleServiceType> _serviceTypes = const [];

  /// Every service type, live (labels and icons).
  List<VehicleServiceType> get serviceTypes => _serviceTypes;

  Map<String, VehicleServiceType> _typeById = const {};

  /// [serviceTypes] by id, rebuilt only when they change.
  Map<String, VehicleServiceType> get typeById => _typeById;

  bool _serviceTypesLoading = true;

  /// Whether the service types haven't arrived yet, so an empty
  /// [serviceTypes] doesn't mean "no service types".
  bool get serviceTypesLoading => _serviceTypesLoading;

  /// Stores a new reminder (its `id` is ignored) and returns the stored copy.
  late final Command1<VehicleServiceReminder, VehicleServiceReminder> add;

  /// Overwrites a reminder, matched by id.
  late final Command1<void, VehicleServiceReminder> edit;

  /// Deletes the reminder with the given id.
  late final Command1<void, String> delete;

  /// Lists the reminders of [vehicleId] (all vehicles when null), starting
  /// again from the first page; the previous query is cancelled.
  @override
  void onVehicleFilterChanged(String? vehicleId) =>
      _reminders.watch(_watchReminders(vehicleId));

  /// Loads the next page of reminders; ignored while loading or when none
  /// are left.
  void loadMore() => _reminders.loadMore();

  /// The epoch day time thresholds are counted on: the device's local date
  /// when last read (see [refreshToday]).
  int get today => _day;

  /// Reads today's date again and, when the day has changed, recomputes
  /// every reminder's progress and notifies listeners.
  ///
  /// Called when the app comes back to the foreground.
  void refreshToday() {
    final day = _today();
    if (day == _day) return;
    _day = day;
    _updateTracker();
    notifyListeners();
  }

  /// How far [reminder] has gone towards its next service, by km, by time
  /// or both.
  ReminderProgress progressFor(VehicleServiceReminder reminder) =>
      _tracker.progressFor(reminder);

  /// Whether any loaded reminder is overdue on any threshold.
  bool get anyOverdue => _tracker.anyOverdue(reminders);

  /// The latest service of [reminder]'s kind on its vehicle, if any (the
  /// "last service" date).
  ServiceTypeLastService? lastServiceFor(VehicleServiceReminder reminder) =>
      _tracker.lastServiceFor(reminder);

  /// How many loaded reminders are overdue on any threshold (the
  /// Promemoria badge).
  int get overdueCount =>
      reminders.where((r) => progressFor(r).isOverdue).length;

  /// The loaded reminders, most urgent first: overdue ones, then by
  /// overall [ReminderProgress.progress] descending (the higher of km and
  /// time); ties keep the list order (the Services supporting pane).
  ///
  /// Sorted once per change of the reminders, the odometer data or the day.
  List<VehicleServiceReminder> get remindersByUrgency =>
      _remindersByUrgency ??= _rankByUrgency();

  List<VehicleServiceReminder>? _remindersByUrgency;

  List<VehicleServiceReminder> _rankByUrgency() {
    final ranked = [
      for (final (i, r) in reminders.indexed) (i, r, progressFor(r)),
    ];
    ranked.sort((a, b) {
      if (a.$3.isOverdue != b.$3.isOverdue) return a.$3.isOverdue ? -1 : 1;
      final byProgress = b.$3.progress.compareTo(a.$3.progress);
      return byProgress != 0 ? byProgress : a.$1.compareTo(b.$1);
    });
    return List.unmodifiable([for (final (_, r, _) in ranked) r]);
  }

  void _onRemindersChanged() {
    _remindersByUrgency = null;
    notifyListeners();
    // Ignored while a page loads or when none are left, so this asks for
    // the next page once each page arrives.
    if (loadAllPages && _remindersReady) _reminders.loadMore();
  }

  WatchPage<VehicleServiceReminder> _watchReminders(String? vehicleId) =>
      (limit) =>
          _reminderRepository.watchPage(vehicleId: vehicleId, limit: limit);

  void _updateTracker() {
    _remindersByUrgency = null;
    _tracker = _buildTracker();
  }

  ReminderTracker _buildTracker() => ReminderTracker(
    maxRefuelOdometers: _maxRefuelOdometers,
    maxServiceOdometers: _maxServiceOdometers,
    lastServices: _lastServices,
    vehicles: allVehicles,
    today: _day,
  );

  StreamSubscription<List<T>> _listen<T>(
    Stream<List<T>> stream,
    void Function(List<T> rows) onData,
  ) => stream.listen(
    (rows) {
      onData(List.unmodifiable(rows));
      _streamError = null;
      notifyListeners();
    },
    onError: (Object error) {
      _streamError = error;
      notifyListeners();
    },
  );

  @override
  void dispose() {
    _lifecycle.dispose();
    _reminders.dispose();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    add.dispose();
    edit.dispose();
    delete.dispose();
    super.dispose();
  }
}
