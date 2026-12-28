import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/vehicle_refuel_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../../../data/repositories/vehicle_service_repository.dart';
import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_count.dart';
import '../../../domain/models/vehicle_max_odometer.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/view_models/paged_list.dart';

/// State and actions of the vehicles tab.
///
/// Holds the paged vehicle list (brand, then model), every vehicle for
/// pickers, and per-vehicle refuel count, service count and current
/// odometer for the vehicle cards. [save] and [delete] report failures
/// through their [Result]: a `SaveVehicleError` or a `DeleteVehicleError`.
class VehiclesViewModel extends ChangeNotifier {
  /// Creates the ViewModel and subscribes to its streams.
  VehiclesViewModel({
    required VehicleRepository vehicleRepository,
    required VehicleRefuelRepository refuelRepository,
    required VehicleServiceRepository serviceRepository,
    int pageSize = 20,
  }) : _vehicleRepository = vehicleRepository {
    _vehicles = PagedList<Vehicle>(
      watch: (limit) => vehicleRepository.watchPage(limit: limit),
      onChanged: notifyListeners,
      pageSize: pageSize,
    );
    _subscriptions.addAll([
      vehicleRepository.watchAll().listen((vehicles) {
        _allVehicles = List.unmodifiable(vehicles);
        notifyListeners();
      }, onError: _onStreamError),
      refuelRepository.watchCountByVehicle().listen((counts) {
        _refuelCounts = _countsById(counts);
        notifyListeners();
      }, onError: _onStreamError),
      serviceRepository.watchCountByVehicle().listen((counts) {
        _serviceCounts = _countsById(counts);
        notifyListeners();
      }, onError: _onStreamError),
      refuelRepository.watchMaxOdometerByVehicle().listen((rows) {
        _maxRefuelOdometers = _odometersById(rows);
        notifyListeners();
      }, onError: _onStreamError),
      serviceRepository.watchMaxOdometerByVehicle().listen((rows) {
        _maxServiceOdometers = _odometersById(rows);
        notifyListeners();
      }, onError: _onStreamError),
    ]);
    save = Command1(_save);
    delete = Command1(_delete);
  }

  final VehicleRepository _vehicleRepository;
  late final PagedList<Vehicle> _vehicles;
  final _subscriptions = <StreamSubscription<Object?>>[];

  /// Adds a vehicle whose `id` is empty, otherwise updates it.
  ///
  /// Fails with a `SaveVehicleError` (e.g. `DuplicatePlateError`).
  late final Command1<void, Vehicle> save;

  /// Deletes the vehicle with the given id.
  ///
  /// Fails with the first `DeleteVehicleError` that applies: refuels, then
  /// services, then reminders.
  late final Command1<void, String> delete;

  /// The vehicles loaded so far, by brand then model.
  List<Vehicle> get vehicles => _vehicles.items;

  /// Whether the first page of [vehicles] hasn't arrived yet.
  bool get loading => _vehicles.loading;

  /// Whether more vehicles may exist past [vehicles].
  bool get hasMore => _vehicles.hasMore;

  /// Loads the next page of [vehicles].
  void loadMore() => _vehicles.loadMore();

  List<Vehicle> _allVehicles = const [];

  /// Every vehicle, by brand then model (pickers and filters).
  List<Vehicle> get allVehicles => _allVehicles;

  Object? _error;

  /// The paged [vehicles] stream's error first, otherwise the last error of
  /// [allVehicles] or the per-vehicle stats streams.
  Object? get error => _vehicles.error ?? _error;

  Map<String, int> _refuelCounts = const {};
  Map<String, int> _serviceCounts = const {};
  Map<String, int> _maxRefuelOdometers = const {};
  Map<String, int> _maxServiceOdometers = const {};

  /// The number of refuels of the vehicle with [vehicleId].
  int refuelCountOf(String vehicleId) => _refuelCounts[vehicleId] ?? 0;

  /// The number of services of the vehicle with [vehicleId].
  int serviceCountOf(String vehicleId) => _serviceCounts[vehicleId] ?? 0;

  /// The highest odometer among the refuels and services of the vehicle
  /// with [vehicleId], or `null` when none records one.
  ///
  /// As in the Kotlin app, the purchase odometer is not considered.
  int? currentOdometerOf(String vehicleId) {
    final refuel = _maxRefuelOdometers[vehicleId];
    final service = _maxServiceOdometers[vehicleId];
    return switch ((refuel, service)) {
      (final int r, final int s) => r > s ? r : s,
      (final int r, null) => r,
      (null, final int s) => s,
      (null, null) => null,
    };
  }

  Future<Result<void>> _save(Vehicle vehicle) async {
    if (vehicle.id.isEmpty) {
      return switch (await _vehicleRepository.add(vehicle)) {
        Ok() => const Result.ok(null),
        Error(:final error) => Result.error(error),
      };
    }
    return _vehicleRepository.update(vehicle);
  }

  Future<Result<void>> _delete(String vehicleId) =>
      _vehicleRepository.delete(vehicleId);

  void _onStreamError(Object error) {
    _error = error;
    notifyListeners();
  }

  @override
  void dispose() {
    _vehicles.dispose();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    save.dispose();
    delete.dispose();
    super.dispose();
  }
}

Map<String, int> _countsById(List<VehicleCount> counts) =>
    Map.unmodifiable({for (final row in counts) row.vehicleId: row.count});

Map<String, int> _odometersById(List<VehicleMaxOdometer> rows) =>
    Map.unmodifiable({for (final row in rows) row.vehicleId: row.maxOdometer});
