import 'package:flutter/foundation.dart';

import '../../../domain/models/vehicle.dart';

/// Every vehicle and a vehicle filter, for a list ViewModel whose records
/// belong to a vehicle (refuels, services, reminders).
///
/// The ViewModel feeds each emission of the vehicles stream to
/// [updateVehicles] and reloads its list in [onVehicleFilterChanged]. When
/// the filtered vehicle is deleted (from the Veicoli tab, which keeps the
/// other tabs alive) the filter goes back to every vehicle.
mixin VehicleFilter on ChangeNotifier {
  List<Vehicle> _allVehicles = const [];

  /// Every vehicle, for the filter picker and to show vehicle names.
  List<Vehicle> get allVehicles => _allVehicles;

  Map<String, Vehicle> _vehicleById = const {};

  /// [allVehicles] by id, rebuilt only when the vehicles change; a record
  /// whose vehicle is gone finds no entry.
  Map<String, Vehicle> get vehicleById => _vehicleById;

  String? _vehicleFilter;

  /// The id of the vehicle whose records are listed, `null` for all.
  String? get vehicleFilter => _vehicleFilter;

  /// Lists the records of [vehicleId] (all when `null`), from page one.
  void setVehicleFilter(String? vehicleId) {
    if (vehicleId == _vehicleFilter) return;
    _vehicleFilter = vehicleId;
    onVehicleFilterChanged(vehicleId);
  }

  /// Starts with [vehicleId] selected, without [onVehicleFilterChanged]:
  /// for a constructor, before the list subscribes. An id no vehicle has
  /// is dropped by the first [updateVehicles].
  @protected
  void initVehicleFilter(String? vehicleId) => _vehicleFilter = vehicleId;

  /// Reloads the list for [vehicleId] (all when `null`).
  @protected
  void onVehicleFilterChanged(String? vehicleId);

  /// Stores the latest [vehicles] and drops a filter on a deleted vehicle.
  /// Does not notify: the caller does, once its own state is updated.
  @protected
  void updateVehicles(List<Vehicle> vehicles) {
    _allVehicles = List.unmodifiable(vehicles);
    _vehicleById = Map.unmodifiable({for (final v in vehicles) v.id: v});
    if (_vehicleFilter case final id? when !_vehicleById.containsKey(id)) {
      setVehicleFilter(null);
    }
  }
}
