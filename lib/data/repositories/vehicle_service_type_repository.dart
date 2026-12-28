import '../../domain/models/delete_service_type_error.dart';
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

  /// Deletes the service type with [id] unless records still use it.
  ///
  /// A deliberate deviation from the Kotlin app, which deletes unguarded
  /// (roadmap D4). Checks run in order and the first hit is returned as a
  /// [DeleteServiceTypeError]: services ([ServiceTypeHasServicesError]),
  /// reminders ([ServiceTypeHasServiceRemindersError]). Other failures are
  /// returned as the original exception.
  Future<Result<void>> delete(String id);
}
