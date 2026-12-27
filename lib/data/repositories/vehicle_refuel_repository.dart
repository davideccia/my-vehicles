import '../../domain/models/vehicle_count.dart';
import '../../domain/models/vehicle_max_odometer.dart';
import '../../domain/models/vehicle_refuel.dart';
import '../../utils/result.dart';

/// The single source of truth for refuels.
abstract class VehicleRefuelRepository {
  /// The first [limit] refuels of [vehicleId] (of every vehicle when null),
  /// newest first, live; grow [limit] to load the next page.
  Stream<List<VehicleRefuel>> watchPage({
    String? vehicleId,
    required int limit,
  });

  /// The number of refuels per vehicle, live; vehicles with none are absent.
  Stream<List<VehicleCount>> watchCountByVehicle();

  /// The highest refuel odometer per vehicle, live; refuels without an
  /// odometer are ignored and vehicles with none are absent.
  Stream<List<VehicleMaxOdometer>> watchMaxOdometerByVehicle();

  /// The highest odometer among [vehicleId]'s refuels, or `null` when none
  /// has one.
  Future<Result<int?>> getMaxOdometerForVehicle(String vehicleId);

  /// Stores [refuel] under a new UUID v4 id (its `id` is ignored) and
  /// returns the stored copy.
  Future<Result<VehicleRefuel>> add(VehicleRefuel refuel);

  /// Overwrites the refuel with the id of [refuel]; a missing id is a no-op.
  Future<Result<void>> update(VehicleRefuel refuel);

  /// Deletes the refuel with [id]; a missing id is a no-op.
  Future<Result<void>> delete(String id);
}
