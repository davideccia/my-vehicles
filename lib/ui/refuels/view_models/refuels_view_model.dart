import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/vehicle_refuel_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_refuel.dart';
import '../../../domain/use_cases/add_refuel_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/view_models/paged_list.dart';

/// State and actions of the refuels tab.
///
/// Holds a vehicle filter (`null` = every vehicle, not persisted), the paged
/// refuels of that filter and every vehicle for the filter picker and
/// names. Only [add] checks the odometer (through [AddRefuelUseCase]);
/// [edit] and [delete] go straight to the repository (roadmap D4).
class RefuelsViewModel extends ChangeNotifier {
  /// Creates the ViewModel and starts watching refuels and vehicles.
  RefuelsViewModel({
    required this._refuelRepository,
    required VehicleRepository vehicleRepository,
    required this._addRefuelUseCase,
    int pageSize = 20,
  }) {
    _refuels = PagedList<VehicleRefuel>(
      watch: _watchFor(null),
      onChanged: notifyListeners,
      pageSize: pageSize,
    );
    _vehiclesSubscription = vehicleRepository.watchAll().listen(
      (vehicles) {
        _allVehicles = List.unmodifiable(vehicles);
        _dropDeletedVehicleFilter();
        _vehiclesLoading = false;
        _vehiclesError = null;
        notifyListeners();
      },
      onError: (Object error) {
        _vehiclesLoading = false;
        _vehiclesError = error;
        notifyListeners();
      },
    );
    add = Command1(_add);
    edit = Command1(_edit);
    delete = Command1(_delete);
  }

  final VehicleRefuelRepository _refuelRepository;
  final AddRefuelUseCase _addRefuelUseCase;
  late final PagedList<VehicleRefuel> _refuels;
  late final StreamSubscription<List<Vehicle>> _vehiclesSubscription;

  /// Adds a refuel; fails with `OdometerTooLowError` when its odometer is
  /// below the vehicle's highest known reading. Ok holds the stored copy.
  late final Command1<VehicleRefuel, VehicleRefuel> add;

  /// Overwrites a refuel, without any odometer check.
  late final Command1<void, VehicleRefuel> edit;

  /// Deletes the refuel with the given id.
  late final Command1<void, String> delete;

  String? _vehicleFilter;

  /// The id of the vehicle whose refuels are listed, `null` for all.
  String? get vehicleFilter => _vehicleFilter;

  /// The refuels loaded so far, newest first.
  List<VehicleRefuel> get refuels => _refuels.items;

  /// Whether the first page of refuels hasn't arrived yet.
  bool get loading => _refuels.loading;

  /// Whether more refuels may exist beyond [refuels].
  bool get hasMore => _refuels.hasMore;

  /// The last error of the refuels stream, if any.
  Object? get error => _refuels.error;

  List<Vehicle> _allVehicles = const [];

  /// Every vehicle, for the filter picker and to show vehicle names.
  List<Vehicle> get allVehicles => _allVehicles;

  bool _vehiclesLoading = true;

  /// Whether the vehicles haven't arrived yet, so an empty [allVehicles]
  /// doesn't mean "no vehicles".
  bool get vehiclesLoading => _vehiclesLoading;

  Object? _vehiclesError;

  /// The last error of the vehicles stream, if any.
  Object? get vehiclesError => _vehiclesError;

  /// Lists the refuels of [vehicleId] (all when `null`), from page one.
  void setVehicleFilter(String? vehicleId) {
    if (vehicleId == _vehicleFilter) return;
    _vehicleFilter = vehicleId;
    _refuels.watch(_watchFor(vehicleId));
  }

  /// Goes back to every vehicle's refuels when the filtered vehicle is
  /// gone (deleted from the Veicoli tab, which keeps this screen alive).
  void _dropDeletedVehicleFilter() {
    if (_vehicleFilter case final id?
        when !_allVehicles.any((vehicle) => vehicle.id == id)) {
      setVehicleFilter(null);
    }
  }

  /// Loads the next page of refuels.
  void loadMore() => _refuels.loadMore();

  WatchPage<VehicleRefuel> _watchFor(String? vehicleId) =>
      (limit) =>
          _refuelRepository.watchPage(vehicleId: vehicleId, limit: limit);

  Future<Result<VehicleRefuel>> _add(VehicleRefuel refuel) =>
      _addRefuelUseCase(refuel);

  Future<Result<void>> _edit(VehicleRefuel refuel) =>
      _refuelRepository.update(refuel);

  Future<Result<void>> _delete(String id) => _refuelRepository.delete(id);

  @override
  void dispose() {
    _refuels.dispose();
    unawaited(_vehiclesSubscription.cancel());
    add.dispose();
    edit.dispose();
    delete.dispose();
    super.dispose();
  }
}
