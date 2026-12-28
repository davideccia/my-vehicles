import '../../data/repositories/vehicle_refuel_repository.dart';
import '../../data/repositories/vehicle_repository.dart';
import '../../data/repositories/vehicle_service_repository.dart';
import '../../utils/result.dart';
import '../models/save_record_error.dart';
import '../models/vehicle_service.dart';
import '../odometer_guard.dart';
import 'max_odometer.dart';

/// Adds a service unless its odometer is below the vehicle's highest known
/// reading (purchase, refuels and services together).
///
/// Only adding is guarded: edits and deletes go straight to the repository,
/// as in the Kotlin app.
class AddServiceUseCase {
  /// Creates the use case over the three repositories the guard reads.
  AddServiceUseCase({
    required this._vehicleRepository,
    required this._refuelRepository,
    required this._serviceRepository,
  });

  final VehicleRepository _vehicleRepository;
  final VehicleRefuelRepository _refuelRepository;
  final VehicleServiceRepository _serviceRepository;

  /// Stores [service] and returns the stored copy.
  ///
  /// Fails with [OdometerTooLowError] when its odometer is below the
  /// vehicle's maximum (equal is allowed; a null odometer skips the check).
  /// Repository failures are returned unchanged.
  Future<Result<VehicleService>> call(VehicleService service) async {
    if (service.odometer != null) {
      switch (await loadMaxOdometer(
        service.vehicleId,
        vehicleRepository: _vehicleRepository,
        refuelRepository: _refuelRepository,
        serviceRepository: _serviceRepository,
      )) {
        case Error(:final error):
          return Result.error(error);
        case Ok(:final value):
          if (checkOdometer(service.odometer, maxOdometer: value)
              case final error?) {
            return Result.error(error);
          }
      }
    }
    return _serviceRepository.add(service);
  }
}
