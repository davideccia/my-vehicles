import '../models/vehicle_service_reminder.dart';
import 'form_validation.dart';

/// The raw input of the service reminder form.
class const ReminderFormInput({
  /// The id of the edited reminder, or empty for a new one.
  final String id = '',

  /// The id of the selected vehicle, or empty when none is selected.
  final String vehicleId = '',

  /// The id of the selected service type, or empty when none is selected.
  final String vehicleServiceTypeId = '',

  /// The interval in km, as typed.
  final String every = '',
}) {
  /// The input prefilled from an [existing] reminder, for editing it.
  factory ReminderFormInput.fromReminder(VehicleServiceReminder existing) =>
      ReminderFormInput(
        id: existing.id,
        vehicleId: existing.vehicleId,
        vehicleServiceTypeId: existing.vehicleServiceTypeId,
        every: existing.every.toString(),
      );

  /// Returns a copy of this input with the given fields replaced.
  ReminderFormInput copyWith({
    String? vehicleId,
    String? vehicleServiceTypeId,
    String? every,
  }) => ReminderFormInput(
    id: id,
    vehicleId: vehicleId ?? this.vehicleId,
    vehicleServiceTypeId: vehicleServiceTypeId ?? this.vehicleServiceTypeId,
    every: every ?? this.every,
  );
}

/// The per-field errors of the reminder form; null means valid.
class const ReminderFormErrors({
  /// No vehicle selected.
  final FieldError? vehicleId,

  /// No service type selected.
  final FieldError? vehicleServiceTypeId,

  /// The interval is not an integer greater than zero.
  ///
  /// Always [FieldError.required], as in the Kotlin app.
  final FieldError? every,
}) implements FormErrors {
  @override
  bool get hasErrors =>
      vehicleId != null || vehicleServiceTypeId != null || every != null;

  @override
  bool operator ==(Object other) =>
      other is ReminderFormErrors &&
      other.vehicleId == vehicleId &&
      other.vehicleServiceTypeId == vehicleServiceTypeId &&
      other.every == every;

  @override
  int get hashCode => Object.hash(vehicleId, vehicleServiceTypeId, every);

  @override
  String toString() =>
      'ReminderFormErrors(vehicleId: $vehicleId, '
      'vehicleServiceTypeId: $vehicleServiceTypeId, every: $every)';
}

/// Validates the reminder form: vehicle and service type selected, `every`
/// an integer greater than zero. Duplicate reminders are allowed.
final class ReminderFormValidator
    extends
        FormValidator<
          ReminderFormInput,
          ReminderFormErrors,
          VehicleServiceReminder
        > {
  /// Creates the validator.
  const ReminderFormValidator();

  @override
  ReminderFormErrors get noErrors => const ReminderFormErrors();

  @override
  FormValidation<ReminderFormErrors, VehicleServiceReminder> validate(
    ReminderFormInput input,
  ) {
    final every = parseDigits(input.every);
    return outcome(
      ReminderFormErrors(
        vehicleId: requiredTextError(input.vehicleId),
        vehicleServiceTypeId: requiredTextError(input.vehicleServiceTypeId),
        every: every == null || every <= 0 ? FieldError.required : null,
      ),
      () => VehicleServiceReminder(
        id: input.id,
        vehicleId: input.vehicleId,
        vehicleServiceTypeId: input.vehicleServiceTypeId,
        every: every!,
      ),
    );
  }
}
