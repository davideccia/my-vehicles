/// Why a new refuel or service was not saved.
///
/// Returned as the error of a `Result` by the add use cases, so the
/// Kotlin `SaveRecordResult.Success` is the `Ok` case and each failure is a
/// subclass here:
///
/// ```dart
/// final message = switch (error) {
///   OdometerTooLowError(:final maxOdometer) => 'Must be at least $maxOdometer',
/// };
/// ```
sealed class SaveRecordError implements Exception {
  const SaveRecordError();
}

/// The new record's odometer is below the highest reading already known for
/// the vehicle (purchase, refuels and services together).
final class OdometerTooLowError extends SaveRecordError {
  /// Creates the error for a vehicle whose highest reading is [maxOdometer].
  const OdometerTooLowError(this.maxOdometer);

  /// The highest known reading in km; the new odometer must be at least
  /// this.
  final int maxOdometer;

  @override
  bool operator ==(Object other) =>
      other is OdometerTooLowError && other.maxOdometer == maxOdometer;

  @override
  int get hashCode => maxOdometer.hashCode;

  @override
  String toString() =>
      'SaveRecordError: odometer below the maximum of $maxOdometer km';
}
