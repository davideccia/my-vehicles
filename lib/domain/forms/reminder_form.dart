import '../epoch_day.dart';
import '../models/vehicle_service_reminder.dart';
import 'form_validation.dart';

/// The raw input of the service reminder form: a km block ("Ogni [ ] km")
/// and a time block ("Ogni [ ] [giorni|mesi|anni]"), each optional but not
/// both.
class const ReminderFormInput({
  /// The id of the edited reminder, or empty for a new one.
  final String id = '',

  /// The id of the selected vehicle, or empty when none is selected.
  final String vehicleId = '',

  /// The id of the selected service type, or empty when none is selected.
  final String vehicleServiceTypeId = '',

  /// The interval in km, as typed; empty for no km threshold.
  final String every = '',

  /// The number of [intervalUnit]s, as typed; empty for no time threshold.
  final String intervalValue = '',

  /// The selected unit of the time interval, months by default.
  final IntervalUnit intervalUnit = IntervalUnit.months,

  /// The reminder's creation day: today's date for a new reminder, the
  /// stored one when editing (see [ReminderFormInput.fromReminder]).
  ///
  /// Given by the caller, so the domain never reads the clock; its time of
  /// day is dropped when the reminder is built.
  required final DateTime createdAt,
}) {
  /// The input prefilled from an [existing] reminder, for editing it.
  ///
  /// A missing threshold leaves its text empty; without a time interval
  /// the unit stays months. Validating the result gives back [existing].
  factory fromReminder(VehicleServiceReminder existing) => ReminderFormInput(
    id: existing.id,
    vehicleId: existing.vehicleId,
    vehicleServiceTypeId: existing.vehicleServiceTypeId,
    every: existing.every?.toString() ?? '',
    intervalValue: existing.interval?.value.toString() ?? '',
    intervalUnit: existing.interval?.unit ?? IntervalUnit.months,
    createdAt: existing.createdAt,
  );

  /// Returns a copy of this input with the given fields replaced.
  ReminderFormInput copyWith({
    String? vehicleId,
    String? vehicleServiceTypeId,
    String? every,
    String? intervalValue,
    IntervalUnit? intervalUnit,
  }) => ReminderFormInput(
    id: id,
    vehicleId: vehicleId ?? this.vehicleId,
    vehicleServiceTypeId: vehicleServiceTypeId ?? this.vehicleServiceTypeId,
    every: every ?? this.every,
    intervalValue: intervalValue ?? this.intervalValue,
    intervalUnit: intervalUnit ?? this.intervalUnit,
    createdAt: createdAt,
  );
}

/// The errors of the reminder form; null fields and a false [noThreshold]
/// mean valid.
class const ReminderFormErrors({
  /// No vehicle selected.
  final FieldError? vehicleId,

  /// No service type selected.
  final FieldError? vehicleServiceTypeId,

  /// The km interval is filled in but invalid: [FieldError.required] when
  /// it is not a whole number, [FieldError.notPositive] when it is zero.
  final FieldError? every,

  /// The time interval is filled in but invalid: [FieldError.required]
  /// when it is not a whole number, [FieldError.notPositive] when it is
  /// zero, [FieldError.tooLarge] above the unit's
  /// [IntervalUnit.maxValue].
  final FieldError? intervalValue,

  /// Whether both the km and the time interval are empty: a reminder needs
  /// at least one. A form-level error, shown by the two blocks together.
  final bool noThreshold = false,
}) implements FormErrors {
  @override
  bool get hasErrors =>
      vehicleId != null ||
      vehicleServiceTypeId != null ||
      every != null ||
      intervalValue != null ||
      noThreshold;

  @override
  bool operator ==(Object other) =>
      other is ReminderFormErrors &&
      other.vehicleId == vehicleId &&
      other.vehicleServiceTypeId == vehicleServiceTypeId &&
      other.every == every &&
      other.intervalValue == intervalValue &&
      other.noThreshold == noThreshold;

  @override
  int get hashCode => Object.hash(
    vehicleId,
    vehicleServiceTypeId,
    every,
    intervalValue,
    noThreshold,
  );

  @override
  String toString() =>
      'ReminderFormErrors(vehicleId: $vehicleId, '
      'vehicleServiceTypeId: $vehicleServiceTypeId, every: $every, '
      'intervalValue: $intervalValue, noThreshold: $noThreshold)';
}

/// Validates the reminder form: vehicle and service type selected, at least
/// one of the km and time intervals filled in, and each filled-in interval
/// a whole number greater than zero (the time one at most
/// [IntervalUnit.maxValue] of its unit). Duplicate reminders are allowed.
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
    final everyText = input.every.trim();
    final valueText = input.intervalValue.trim();
    final every = parseDigits(everyText);
    final value = parseDigits(valueText);
    return outcome(
      ReminderFormErrors(
        vehicleId: requiredTextError(input.vehicleId),
        vehicleServiceTypeId: requiredTextError(input.vehicleServiceTypeId),
        every: everyText.isEmpty ? null : positiveNumberError(every),
        intervalValue: valueText.isEmpty
            ? null
            : _intervalValueError(value, input.intervalUnit),
        noThreshold: everyText.isEmpty && valueText.isEmpty,
      ),
      () => VehicleServiceReminder(
        id: input.id,
        vehicleId: input.vehicleId,
        vehicleServiceTypeId: input.vehicleServiceTypeId,
        every: every,
        interval: value == null
            ? null
            : ReminderInterval(value: value, unit: input.intervalUnit),
        createdAt: dateOnly(input.createdAt),
      ),
    );
  }

  static FieldError? _intervalValueError(int? value, IntervalUnit unit) =>
      switch (value) {
        final value? when value > unit.maxValue => FieldError.tooLarge,
        _ => positiveNumberError(value),
      };
}
