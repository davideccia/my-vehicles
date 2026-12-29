import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/reports_repository.dart';
import '../../../domain/epoch_day.dart';
import '../../../domain/models/report_data.dart';
import '../../../domain/models/report_filter.dart';
import '../../../domain/models/report_period.dart';
import '../../../domain/models/vehicle.dart';
import '../../../domain/reports/build_report.dart';
import '../../../domain/reports/record_days.dart' as record_days;
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// The load state of the Reports screen (`docs/06-reports.md` §3.4).
sealed class ReportsState {
  const ReportsState();
}

/// No snapshot has arrived yet (also right after a retry).
final class ReportsLoading extends ReportsState {
  /// The loading state.
  const ReportsLoading();
}

/// The data stream failed; [ReportsViewModel.retry] subscribes again.
final class ReportsError extends ReportsState {
  /// The state for a stream [error].
  const ReportsError(this.error);

  /// What the stream reported.
  final Object error;
}

/// There are no vehicles at all: one empty state, no sections (§2.1).
final class ReportsNoVehicles extends ReportsState {
  /// The no-vehicles state.
  const ReportsNoVehicles();
}

/// The report for the current filter and the latest snapshot.
final class ReportsReady extends ReportsState {
  /// The state showing [report].
  const ReportsReady(this.report);

  /// Every section, computed by `buildReport`.
  final Report report;
}

/// State and actions of the Reports tab.
///
/// Watches one [ReportData] snapshot stream and computes the [Report]
/// synchronously from the latest snapshot whenever it or the [filter]
/// changes, so a filter change needs no requery. The filter lives for the
/// session only: it starts at all vehicles and the last 12 months, and
/// goes back to all vehicles when the selected vehicle is deleted.
class ReportsViewModel extends ChangeNotifier {
  /// Creates the ViewModel and subscribes to the report data.
  ///
  /// [today] returns the epoch day of the device's local calendar date;
  /// it defaults to the real clock and is read on every recompute.
  ReportsViewModel({required this._reportsRepository, int Function()? today})
    : _today = today ?? _localToday {
    setVehicle = Command1(_setVehicle);
    setPeriod = Command1(_setPeriod);
    retry = Command0(_retry);
    _subscribe();
  }

  static int _localToday() => toEpochDay(DateTime.now());

  final ReportsRepository _reportsRepository;
  final int Function() _today;

  StreamSubscription<ReportData>? _subscription;
  ReportData? _data;

  ReportFilter _filter = const ReportFilter();

  /// The selected vehicle (null for all) and period.
  ReportFilter get filter => _filter;

  List<Vehicle> _vehicles = const [];

  /// The epoch day of the device's local calendar date, read now; the
  /// period presets resolve against it.
  int get today => _today();

  int? _firstRecordDay;

  /// The epoch day of the earliest refuel or service of any vehicle in the
  /// latest snapshot, where the custom range picker starts; null before
  /// the first snapshot and without records.
  int? get firstRecordDay => _firstRecordDay;

  /// Every vehicle of the latest snapshot, for the vehicle chips; empty
  /// before the first one.
  List<Vehicle> get vehicles => _vehicles;

  /// The vehicle of the filter, or null for all vehicles.
  Vehicle? get selectedVehicle => switch (_filter.vehicleId) {
    final id? => _vehicles.where((v) => v.id == id).firstOrNull,
    null => null,
  };

  ReportsState _state = const ReportsLoading();

  /// Loading, error, no vehicles, or the ready report.
  ReportsState get state => _state;

  /// The day range to show for the selected period: the report's effective
  /// bounds when ready (All time runs from the first record to today), else
  /// the period's own bounds; null for All time without a report or
  /// without records.
  PeriodBounds? get displayedBounds {
    if (_state case ReportsReady(:final report)) return report.effectiveBounds;
    final bounds = _filter.period.resolve(_today());
    return bounds.from != null && bounds.to != null ? bounds : null;
  }

  /// Selects a vehicle by id, or all vehicles with null.
  late final Command1<void, String?> setVehicle;

  /// Selects a period.
  late final Command1<void, ReportPeriod> setPeriod;

  /// Subscribes to the report data again, after a stream error.
  late final Command0<void> retry;

  Future<Result<void>> _setVehicle(String? vehicleId) async {
    _updateFilter(_filter.copyWith(vehicleId: () => vehicleId));
    return const Result.ok(null);
  }

  Future<Result<void>> _setPeriod(ReportPeriod period) async {
    _updateFilter(_filter.copyWith(period: period));
    return const Result.ok(null);
  }

  Future<Result<void>> _retry() async {
    _state = const ReportsLoading();
    _subscribe();
    notifyListeners();
    return const Result.ok(null);
  }

  void _updateFilter(ReportFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    _recompute();
    notifyListeners();
  }

  void _subscribe() {
    unawaited(_subscription?.cancel());
    _subscription = _reportsRepository.watchReportData().listen(
      (data) {
        _data = data;
        _vehicles = List.unmodifiable(data.vehicles);
        _firstRecordDay = record_days.firstRecordDay(data);
        _recompute();
        notifyListeners();
      },
      onError: (Object error) {
        // A filter change must not bring back a report from stale data.
        _data = null;
        _state = ReportsError(error);
        notifyListeners();
      },
    );
  }

  /// Rebuilds [state] from the last snapshot; stays as it is before the
  /// first one.
  void _recompute() {
    final data = _data;
    if (data == null) return;
    if (_filter.vehicleId case final id?
        when !data.vehicles.any((v) => v.id == id)) {
      _filter = _filter.copyWith(vehicleId: () => null);
    }
    _state = data.vehicles.isEmpty
        ? const ReportsNoVehicles()
        : ReportsReady(buildReport(data, _filter, _today()));
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    setVehicle.dispose();
    setPeriod.dispose();
    retry.dispose();
    super.dispose();
  }
}
