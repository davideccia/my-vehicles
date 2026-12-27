import '../../domain/models/delete_vehicle_error.dart';
import '../../domain/models/save_vehicle_error.dart';
import '../../domain/models/vehicle.dart';
import '../../utils/result.dart';

/// The single source of truth for vehicles.
///
/// Lists are ordered by brand, then model.
abstract class VehicleRepository {
  /// The first [limit] vehicles, live; grow [limit] to load the next page.
  Stream<List<Vehicle>> watchPage({required int limit});

  /// Every vehicle, live (vehicle pickers and filters).
  Stream<List<Vehicle>> watchAll();

  /// The vehicle with [id], or `null` when there is none.
  Future<Result<Vehicle?>> getById(String id);

  /// Stores [vehicle] under a new UUID v4 id and returns the stored copy.
  ///
  /// The `id` of [vehicle] is ignored. Fails with a [SaveVehicleError]:
  /// [DuplicatePlateError] when another vehicle has the same plate,
  /// [UnknownSaveVehicleError] otherwise.
  Future<Result<Vehicle>> add(Vehicle vehicle);

  /// Overwrites the vehicle with the id of [vehicle].
  ///
  /// A missing id is a no-op, as in the Kotlin app. Fails like [add].
  Future<Result<void>> update(Vehicle vehicle);

  /// Deletes the vehicle with [id] unless records still reference it.
  ///
  /// The database has no foreign keys, so this is the only integrity check.
  /// Checks run in order and the first hit is returned as a
  /// [DeleteVehicleError]: refuels ([VehicleHasRefuelsError]), services
  /// ([VehicleHasServicesError]), reminders
  /// ([VehicleHasServiceRemindersError]). Other failures are returned as
  /// the original exception.
  Future<Result<void>> delete(String id);
}
