import '../../domain/models/vehicle_service_type.dart';
import '../../utils/result.dart';

/// The single source of truth for service types.
abstract class VehicleServiceTypeRepository {
  /// Every service type ordered by label, live.
  Stream<List<VehicleServiceType>> watchAll();

  /// Stores [type] under a new UUID v4 id (its `id` is ignored) and returns
  /// the stored copy.
  Future<Result<VehicleServiceType>> add(VehicleServiceType type);

  /// Overwrites the service type with the id of [type]; a missing id is a
  /// no-op.
  Future<Result<void>> update(VehicleServiceType type);

  /// Deletes the service type with [id].
  ///
  /// Unguarded, as in the Kotlin app (roadmap D4): services and reminders of
  /// this type are left pointing at a missing type.
  Future<Result<void>> delete(String id);
}
