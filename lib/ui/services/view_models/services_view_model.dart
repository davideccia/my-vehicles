import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/vehicle_repository.dart';
import '../../../data/repositories/vehicle_service_repository.dart';
import '../../../data/repositories/vehicle_service_type_repository.dart';
import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_service.dart';
import '../../../domain/models/vehicle_service_type.dart';
import '../../../domain/use_cases/add_service_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/view_models/paged_list.dart';

/// State and actions of the services tab.
///
/// Holds a vehicle filter (`null` = every vehicle, not persisted), the paged
/// services of that filter, every vehicle for the filter picker and names,
/// and every service type for labels and icons. Only [add] checks the odometer (through [AddServiceUseCase]);
/// [edit] and [delete] go straight to the repository (roadmap D4).
class ServicesViewModel extends ChangeNotifier {
  /// Creates the ViewModel and starts watching services, vehicles and
  /// service types.
  ServicesViewModel({
    required this._serviceRepository,
    required VehicleRepository vehicleRepository,
    required VehicleServiceTypeRepository serviceTypeRepository,
    required this._addServiceUseCase,
    int pageSize = 20,
  }) {
    _services = PagedList<VehicleService>(
      watch: _watchFor(null),
      onChanged: notifyListeners,
      pageSize: pageSize,
    );
    _vehiclesSubscription = vehicleRepository.watchAll().listen(
      (vehicles) {
        _allVehicles = List.unmodifiable(vehicles);
        _dropDeletedVehicleFilter();
        _vehiclesError = null;
        notifyListeners();
      },
      onError: (Object error) {
        _vehiclesError = error;
        notifyListeners();
      },
    );
    _serviceTypesSubscription = serviceTypeRepository.watchAll().listen(
      (types) {
        _serviceTypes = List.unmodifiable(types);
        _serviceTypesError = null;
        notifyListeners();
      },
      onError: (Object error) {
        _serviceTypesError = error;
        notifyListeners();
      },
    );
    add = Command1(_add);
    edit = Command1(_edit);
    delete = Command1(_delete);
  }

  final VehicleServiceRepository _serviceRepository;
  final AddServiceUseCase _addServiceUseCase;
  late final PagedList<VehicleService> _services;
  late final StreamSubscription<List<Vehicle>> _vehiclesSubscription;
  late final StreamSubscription<List<VehicleServiceType>>
  _serviceTypesSubscription;

  /// Adds a service; fails with `OdometerTooLowError` when its odometer is
  /// below the vehicle's highest known reading. Ok holds the stored copy.
  late final Command1<VehicleService, VehicleService> add;

  /// Overwrites a service, without any odometer check.
  late final Command1<void, VehicleService> edit;

  /// Deletes the service with the given id.
  late final Command1<void, String> delete;

  String? _vehicleFilter;

  /// The id of the vehicle whose services are listed, `null` for all.
  String? get vehicleFilter => _vehicleFilter;

  /// The services loaded so far, newest first.
  List<VehicleService> get services => _services.items;

  /// Whether the first page of services hasn't arrived yet.
  bool get loading => _services.loading;

  /// Whether more services may exist beyond [services].
  bool get hasMore => _services.hasMore;

  /// The last error of the services stream, if any.
  Object? get error => _services.error;

  List<Vehicle> _allVehicles = const [];

  /// Every vehicle, for the filter picker and to show vehicle names.
  List<Vehicle> get allVehicles => _allVehicles;

  Object? _vehiclesError;

  /// The last error of the vehicles stream, if any.
  Object? get vehiclesError => _vehiclesError;

  List<VehicleServiceType> _serviceTypes = const [];

  /// Every service type ordered by label, for labels, icons and pickers.
  List<VehicleServiceType> get serviceTypes => _serviceTypes;

  Object? _serviceTypesError;

  /// The last error of the service types stream, if any.
  Object? get serviceTypesError => _serviceTypesError;

  /// Lists the services of [vehicleId] (all when `null`), from page one.
  void setVehicleFilter(String? vehicleId) {
    if (vehicleId == _vehicleFilter) return;
    _vehicleFilter = vehicleId;
    _services.watch(_watchFor(vehicleId));
  }

  /// Goes back to every vehicle's services when the filtered vehicle is
  /// gone (deleted from the Veicoli tab, which keeps this screen alive).
  void _dropDeletedVehicleFilter() {
    if (_vehicleFilter case final id?
        when !_allVehicles.any((vehicle) => vehicle.id == id)) {
      setVehicleFilter(null);
    }
  }

  /// Loads the next page of services.
  void loadMore() => _services.loadMore();

  WatchPage<VehicleService> _watchFor(String? vehicleId) =>
      (limit) =>
          _serviceRepository.watchPage(vehicleId: vehicleId, limit: limit);

  Future<Result<VehicleService>> _add(VehicleService service) =>
      _addServiceUseCase(service);

  Future<Result<void>> _edit(VehicleService service) =>
      _serviceRepository.update(service);

  Future<Result<void>> _delete(String id) => _serviceRepository.delete(id);

  @override
  void dispose() {
    _services.dispose();
    unawaited(_vehiclesSubscription.cancel());
    unawaited(_serviceTypesSubscription.cancel());
    add.dispose();
    edit.dispose();
    delete.dispose();
    super.dispose();
  }
}
