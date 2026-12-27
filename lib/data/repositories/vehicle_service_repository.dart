import '../../domain/models/service_type_last_service.dart';
import '../../domain/models/vehicle_count.dart';
import '../../domain/models/vehicle_max_odometer.dart';
import '../../domain/models/vehicle_service.dart';
import '../../utils/result.dart';

/// The single source of truth for services.
abstract class VehicleServiceRepository {
  /// The first [limit] services of [vehicleId] (of every vehicle when null),
  /// newest first, live; grow [limit] to load the next page.
  Stream<List<VehicleService>> watchPage({
    String? vehicleId,
    required int limit,
  });

  /// The number of services per vehicle, live; vehicles with none are
  /// absent.
  Stream<List<VehicleCount>> watchCountByVehicle();

  /// The highest service odometer per vehicle, live; services without an
  /// odometer are ignored and vehicles with none are absent.
  Stream<List<VehicleMaxOdometer>> watchMaxOdometerByVehicle();

  /// The latest service per (vehicle, service type), live; a missing
  /// odometer is reported as 0 (reminder progress).
  Stream<List<ServiceTypeLastService>> watchLastServiceByVehicleAndType();

  /// The highest odometer among [vehicleId]'s services, or `null` when none
  /// has one.
  Future<Result<int?>> getMaxOdometerForVehicle(String vehicleId);

  /// Stores [service] under a new UUID v4 id (its `id` is ignored) and
  /// returns the stored copy.
  Future<Result<VehicleService>> add(VehicleService service);

  /// Overwrites the service with the id of [service]; a missing id is a
  /// no-op.
  Future<Result<void>> update(VehicleService service);

  /// Deletes the service with [id]; a missing id is a no-op.
  Future<Result<void>> delete(String id);
}
