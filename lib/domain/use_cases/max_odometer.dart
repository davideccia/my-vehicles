import '../../data/repositories/vehicle_refuel_repository.dart';
import '../../data/repositories/vehicle_repository.dart';
import '../../data/repositories/vehicle_service_repository.dart';
import '../../utils/result.dart';
import '../odometer_guard.dart';

/// The highest known odometer of vehicle [vehicleId], or null when none is
/// known: the maximum of its purchase reading, refuels and services (see
/// [maxOdometerFor]).
///
/// A missing vehicle counts as having no purchase reading. The first failing
/// repository call is returned as is.
Future<Result<int?>> loadMaxOdometer(
  String vehicleId, {
  required VehicleRepository vehicleRepository,
  required VehicleRefuelRepository refuelRepository,
  required VehicleServiceRepository serviceRepository,
}) async {
  final int? purchase;
  switch (await vehicleRepository.getById(vehicleId)) {
    case Ok(:final value):
      purchase = value?.purchaseOdometer;
    case Error(:final error):
      return Result.error(error);
  }
  final int? refuel;
  switch (await refuelRepository.getMaxOdometerForVehicle(vehicleId)) {
    case Ok(:final value):
      refuel = value;
    case Error(:final error):
      return Result.error(error);
  }
  final int? service;
  switch (await serviceRepository.getMaxOdometerForVehicle(vehicleId)) {
    case Ok(:final value):
      service = value;
    case Error(:final error):
      return Result.error(error);
  }
  return Result.ok(
    maxOdometerFor(
      purchaseOdometer: purchase,
      maxRefuelOdometer: refuel,
      maxServiceOdometer: service,
    ),
  );
}
