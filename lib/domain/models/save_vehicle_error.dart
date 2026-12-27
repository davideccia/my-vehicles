/// Why a vehicle could not be inserted or updated.
///
/// ```dart
/// final message = switch (error) {
///   DuplicatePlateError() => 'Plate already in use',
///   UnknownSaveVehicleError() => 'Could not save the vehicle',
/// };
/// ```
sealed class SaveVehicleError implements Exception {
  const SaveVehicleError();
}

/// Another vehicle already has the same plate number.
///
/// Raised from the unique index on the plate number, not from a pre-check.
final class DuplicatePlateError extends SaveVehicleError {
  /// Creates the error.
  const DuplicatePlateError();

  @override
  String toString() => 'SaveVehicleError: duplicate plate number';
}

/// Saving failed for any reason other than a duplicate plate.
final class UnknownSaveVehicleError extends SaveVehicleError {
  /// Creates the error wrapping the original [cause] and its [stackTrace].
  const UnknownSaveVehicleError(this.cause, [this.stackTrace]);

  /// The error thrown while saving.
  final Object cause;

  /// Where [cause] was thrown, if known.
  final StackTrace? stackTrace;

  @override
  String toString() => 'SaveVehicleError: $cause';
}
