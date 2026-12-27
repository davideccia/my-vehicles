/// Why a vehicle cannot be deleted.
///
/// The database has no foreign keys, so these guards are the only thing
/// keeping records from pointing at a missing vehicle. They are checked in
/// declaration order and the first that applies is reported:
///
/// ```dart
/// final message = switch (error) {
///   VehicleHasRefuelsError() => 'Delete its refuels first',
///   VehicleHasServicesError() => 'Delete its services first',
///   VehicleHasServiceRemindersError() => 'Delete its reminders first',
/// };
/// ```
sealed class DeleteVehicleError implements Exception {
  const DeleteVehicleError();
}

/// The vehicle still has refuels.
final class VehicleHasRefuelsError extends DeleteVehicleError {
  /// Creates the error.
  const VehicleHasRefuelsError();

  @override
  String toString() => 'DeleteVehicleError: the vehicle has refuels';
}

/// The vehicle has no refuels but still has services.
final class VehicleHasServicesError extends DeleteVehicleError {
  /// Creates the error.
  const VehicleHasServicesError();

  @override
  String toString() => 'DeleteVehicleError: the vehicle has services';
}

/// The vehicle has no refuels or services but still has service reminders.
final class VehicleHasServiceRemindersError extends DeleteVehicleError {
  /// Creates the error.
  const VehicleHasServiceRemindersError();

  @override
  String toString() => 'DeleteVehicleError: the vehicle has service reminders';
}
