/// The odometer monotonicity rule applied when a refuel or service is
/// added: refuels, services and the purchase reading share one increasing
/// sequence per vehicle.
///
/// Edits and deletes are never checked, as in the Kotlin app.
library;

import 'models/save_record_error.dart';

/// The highest known odometer of a vehicle, or null when none is known.
///
/// Takes the maximum over the non-null readings among [purchaseOdometer],
/// [maxRefuelOdometer] and [maxServiceOdometer].
int? maxOdometerFor({
  int? purchaseOdometer,
  int? maxRefuelOdometer,
  int? maxServiceOdometer,
}) {
  int? max;
  for (final value in [
    purchaseOdometer,
    maxRefuelOdometer,
    maxServiceOdometer,
  ]) {
    if (value != null && (max == null || value > max)) max = value;
  }
  return max;
}

/// The error for adding a record with [odometer] to a vehicle whose highest
/// known reading is [maxOdometer], or null when the record may be saved.
///
/// The comparison is strict: a reading equal to [maxOdometer] is allowed.
/// A null [odometer] or a null [maxOdometer] always passes.
OdometerTooLowError? checkOdometer(int? odometer, {required int? maxOdometer}) {
  if (odometer != null && maxOdometer != null && odometer < maxOdometer) {
    return OdometerTooLowError(maxOdometer);
  }
  return null;
}
