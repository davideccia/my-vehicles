/// The rows one report reads, filtered by vehicle once
/// (`docs/06-reports.md` §2.1, §3.1).
library;

import '../epoch_day.dart';
import '../models/report_data.dart';
import '../models/report_filter.dart';
import '../models/report_period.dart';
import '../models/service_type_last_service.dart';
import '../models/vehicle.dart';
import '../models/vehicle_max_odometer.dart';
import '../models/vehicle_refuel.dart';
import '../models/vehicle_service.dart';
import '../models/vehicle_service_reminder.dart';
import '../models/vehicle_service_type.dart';
import '../reminder_progress.dart';
import 'buckets.dart';
import 'ordering.dart';

/// A [ReportData] snapshot narrowed to the filter's vehicle scope, with
/// the period resolved and the chart buckets planned.
///
/// Rows whose vehicle is not in [ReportData.vehicles] are dropped here, so
/// no section sees them. Refuels and services are sorted chronologically
/// ([compareRefuels], [compareServices]); [vehicles] by name.
class ReportScope {
  ReportScope._({
    required this.today,
    required this.bounds,
    required this.allVehicles,
    required this.vehicles,
    required this.refuels,
    required this.services,
    required this.reminders,
    required this.serviceTypeById,
  }) : _vehicleById = {for (final v in vehicles) v.id: v};

  /// Narrows [data] to [filter]'s vehicle (all vehicles when its id is
  /// null) and resolves its period against epoch day [today].
  factory ReportScope.of(ReportData data, ReportFilter filter, int today) {
    final vehicleId = filter.vehicleId;
    final vehicles = [
      for (final v in data.vehicles)
        if (vehicleId == null || v.id == vehicleId) v,
    ]..sort(compareVehicleNames);
    final ids = {for (final v in vehicles) v.id};
    return ReportScope._(
      today: today,
      bounds: filter.period.resolve(today),
      allVehicles: vehicleId == null,
      vehicles: vehicles,
      refuels: [
        for (final r in data.refuels)
          if (ids.contains(r.vehicleId)) r,
      ]..sort(compareRefuels),
      services: [
        for (final s in data.services)
          if (ids.contains(s.vehicleId)) s,
      ]..sort(compareServices),
      reminders: [
        for (final r in data.reminders)
          if (ids.contains(r.vehicleId)) r,
      ],
      serviceTypeById: {for (final t in data.serviceTypes) t.id: t},
    );
  }

  /// The epoch day of the current local date.
  final int today;

  /// The filter's period resolved against [today].
  final PeriodBounds bounds;

  /// Whether the filter is All vehicles (rather than one vehicle).
  final bool allVehicles;

  /// The vehicles in scope, by name.
  final List<Vehicle> vehicles;

  /// Every refuel of the vehicles in scope, of any date.
  final List<VehicleRefuel> refuels;

  /// Every service of the vehicles in scope, of any date.
  final List<VehicleService> services;

  /// Every reminder of the vehicles in scope.
  final List<VehicleServiceReminder> reminders;

  /// Every service type by id (not narrowed: types are shared).
  final Map<String, VehicleServiceType> serviceTypeById;

  final Map<String, Vehicle> _vehicleById;

  /// The refuels dated in [bounds].
  late final List<VehicleRefuel> refuelsInPeriod = [
    for (final r in refuels)
      if (bounds.contains(toEpochDay(r.date))) r,
  ];

  /// The services dated in [bounds].
  late final List<VehicleService> servicesInPeriod = [
    for (final s in services)
      if (bounds.contains(toEpochDay(s.date))) s,
  ];

  /// The chart buckets of [bounds]; an unbounded period spans the refuel
  /// and service dates in scope.
  late final BucketPlan buckets = bucketPlan(
    bounds,
    today: today,
    recordDates: [
      for (final r in refuels) toEpochDay(r.date),
      for (final s in services) toEpochDay(s.date),
    ],
  );

  /// The vehicle in scope with [id]; every record in scope has one.
  Vehicle vehicle(String id) => _vehicleById[id]!;

  /// The service type with [id], or null when there is none.
  VehicleServiceType? serviceType(String id) => serviceTypeById[id];

  /// [refuels] of vehicle [vehicleId].
  List<VehicleRefuel> refuelsOf(String vehicleId) =>
      _refuelsByVehicle[vehicleId] ?? const [];

  /// [services] of vehicle [vehicleId].
  List<VehicleService> servicesOf(String vehicleId) =>
      _servicesByVehicle[vehicleId] ?? const [];

  late final Map<String, List<VehicleRefuel>> _refuelsByVehicle = _groupBy(
    refuels,
    (r) => r.vehicleId,
  );

  late final Map<String, List<VehicleService>> _servicesByVehicle = _groupBy(
    services,
    (s) => s.vehicleId,
  );

  /// The latest service per (vehicle, type) by [compareServices].
  late final Map<(String, String), VehicleService> latestServiceByType = {
    // services is sorted ascending, so the last write per key is the latest.
    for (final s in services) (s.vehicleId, s.vehicleServiceTypeId): s,
  };

  /// Current odometers and last services as the Reminders screen sees them
  /// (`ReminderOdometers`), computed from the rows in scope.
  late final ReminderOdometers odometers = ReminderOdometers(
    maxRefuelOdometers: _maxOdometers(
      refuels.map((r) => (r.vehicleId, r.odometer)),
    ),
    maxServiceOdometers: _maxOdometers(
      services.map((s) => (s.vehicleId, s.odometer)),
    ),
    lastServices: [
      for (final s in latestServiceByType.values)
        ServiceTypeLastService(
          vehicleId: s.vehicleId,
          vehicleServiceTypeId: s.vehicleServiceTypeId,
          lastOdometer: s.odometer ?? 0,
          lastDate: s.date,
          lastAmount: s.amount,
        ),
    ],
  );
}

Map<String, List<T>> _groupBy<T>(List<T> items, String Function(T) key) {
  final groups = <String, List<T>>{};
  for (final item in items) {
    (groups[key(item)] ??= []).add(item);
  }
  return groups;
}

List<VehicleMaxOdometer> _maxOdometers(Iterable<(String, int?)> readings) {
  final max = <String, int>{};
  for (final (vehicleId, odometer) in readings) {
    if (odometer == null) continue;
    final current = max[vehicleId];
    if (current == null || odometer > current) max[vehicleId] = odometer;
  }
  return [
    for (final MapEntry(:key, :value) in max.entries)
      VehicleMaxOdometer(vehicleId: key, maxOdometer: value),
  ];
}
