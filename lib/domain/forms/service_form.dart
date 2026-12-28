import '../decimal_input.dart';
import '../models/vehicle_service.dart';
import 'form_validation.dart';

/// The raw input of the service form.
class const ServiceFormInput({
  /// The service date; the UI defaults it to today.
  required final DateTime date,

  /// The id of the edited service, or empty for a new one.
  final String id = '',

  /// The id of the selected vehicle, or empty when none is selected.
  final String vehicleId = '',

  /// The id of the selected service type, or empty when none is selected.
  final String vehicleServiceTypeId = '',

  /// The amount in euro, as typed (`,` or `.` decimal separator).
  final String amount = '',

  /// The odometer in km, as typed.
  final String odometer = '',

  /// Where the service was done, as typed.
  final String place = '',

  /// Free-text notes, as typed.
  final String notes = '',
}) {
  /// The input prefilled from an [existing] service, for editing it.
  factory ServiceFormInput.fromService(VehicleService existing) =>
      ServiceFormInput(
        id: existing.id,
        vehicleId: existing.vehicleId,
        vehicleServiceTypeId: existing.vehicleServiceTypeId,
        date: existing.date,
        amount: formatDecimal(existing.amount, 2),
        odometer: existing.odometer?.toString() ?? '',
        place: existing.place ?? '',
        notes: existing.notes ?? '',
      );

  /// Returns a copy of this input with the given fields replaced.
  ServiceFormInput copyWith({
    String? vehicleId,
    String? vehicleServiceTypeId,
    DateTime? date,
    String? amount,
    String? odometer,
    String? place,
    String? notes,
  }) => ServiceFormInput(
    id: id,
    vehicleId: vehicleId ?? this.vehicleId,
    vehicleServiceTypeId: vehicleServiceTypeId ?? this.vehicleServiceTypeId,
    date: date ?? this.date,
    amount: amount ?? this.amount,
    odometer: odometer ?? this.odometer,
    place: place ?? this.place,
    notes: notes ?? this.notes,
  );
}

/// The per-field errors of the service form; null means valid.
class const ServiceFormErrors({
  /// No vehicle selected.
  final FieldError? vehicleId,

  /// No service type selected (also when no service type exists).
  final FieldError? vehicleServiceTypeId,

  /// The amount is missing, unparsable or not greater than zero.
  final FieldError? amount,

  /// The odometer is missing.
  final FieldError? odometer,
}) implements FormErrors {
  @override
  bool get hasErrors =>
      vehicleId != null ||
      vehicleServiceTypeId != null ||
      amount != null ||
      odometer != null;

  @override
  bool operator ==(Object other) =>
      other is ServiceFormErrors &&
      other.vehicleId == vehicleId &&
      other.vehicleServiceTypeId == vehicleServiceTypeId &&
      other.amount == amount &&
      other.odometer == odometer;

  @override
  int get hashCode =>
      Object.hash(vehicleId, vehicleServiceTypeId, amount, odometer);

  @override
  String toString() =>
      'ServiceFormErrors(vehicleId: $vehicleId, '
      'vehicleServiceTypeId: $vehicleServiceTypeId, amount: $amount, '
      'odometer: $odometer)';
}

/// Validates the service form.
///
/// Vehicle, service type, amount and odometer are required; the amount
/// must be greater than zero (a D4 deviation). Place and notes are saved
/// trimmed, blank as null. The odometer-too-low rule needs the database
/// and is checked on save, not here.
final class ServiceFormValidator
    extends FormValidator<ServiceFormInput, ServiceFormErrors, VehicleService> {
  /// Creates the validator.
  const ServiceFormValidator();

  @override
  ServiceFormErrors get noErrors => const ServiceFormErrors();

  @override
  FormValidation<ServiceFormErrors, VehicleService> validate(
    ServiceFormInput input,
  ) {
    final amount = parseDecimal(input.amount);
    final odometer = parseDigits(input.odometer);
    return outcome(
      ServiceFormErrors(
        vehicleId: requiredTextError(input.vehicleId),
        vehicleServiceTypeId: requiredTextError(input.vehicleServiceTypeId),
        amount: positiveNumberError(amount),
        odometer: odometer == null ? FieldError.required : null,
      ),
      () => VehicleService(
        id: input.id,
        vehicleId: input.vehicleId,
        vehicleServiceTypeId: input.vehicleServiceTypeId,
        date: input.date,
        amount: amount!,
        place: trimToNull(input.place),
        notes: trimToNull(input.notes),
        odometer: odometer,
      ),
    );
  }
}
