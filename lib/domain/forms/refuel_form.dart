import '../decimal_input.dart';
import '../models/vehicle_refuel.dart';
import '../refuel_calculator.dart';
import 'form_validation.dart';

/// The raw input of the refuel form, with the liters auto-compute.
///
/// While [userEditedLiters] is false, every change of the unit price or the
/// total price ([withUnitPrice], [withTotalPrice]) recomputes [liters] with
/// [litersFromTotal], rounded up to two decimals; when either price is
/// missing or the unit price is zero, [liters] is left as it is. The first
/// edit of the liters field ([withLiters]) turns the auto-compute off for
/// the rest of the form session, even if the field is then cleared. An
/// edit form starts with the auto-compute on too.
class const RefuelFormInput({
  /// The refuel date; the UI defaults it to today.
  required final DateTime date,

  /// The id of the edited refuel, or empty for a new one.
  final String id = '',

  /// The id of the selected vehicle, or empty when none is selected.
  final String vehicleId = '',

  /// The price per unit of fuel in euro, as typed.
  final String unitPrice = '',

  /// The total paid in euro, as typed.
  final String totalPrice = '',

  /// The quantity of fuel, as typed or auto-computed.
  final String liters = '',

  /// Whether the user has typed in the liters field, which stops the
  /// auto-compute.
  final bool userEditedLiters = false,

  /// The odometer in km, as typed.
  final String odometer = '',

  /// Where the vehicle was refuelled, as typed.
  final String place = '',

  /// Whether a tank level is recorded.
  final bool tankStatusEnabled = false,

  /// The tank level slider value, 0 to 100; saved truncated to an int.
  final double tankStatus = 50,
}) {
  /// The input prefilled from an [existing] refuel, for editing it.
  ///
  /// Prices and liters use the edit-form formats: unit price with three
  /// decimals, liters and total with two.
  factory RefuelFormInput.fromRefuel(VehicleRefuel existing) => RefuelFormInput(
    id: existing.id,
    vehicleId: existing.vehicleId,
    date: existing.date,
    unitPrice: formatDecimal(existing.unitPrice, 3),
    totalPrice: formatDecimal(existing.totalPrice, 2),
    liters: formatDecimal(existing.liters, 2),
    odometer: existing.odometer?.toString() ?? '',
    place: existing.place ?? '',
    tankStatusEnabled: existing.tankStatus != null,
    tankStatus: existing.tankStatus?.toDouble() ?? 50,
  );

  /// This input with the unit price set to [text], liters recomputed.
  RefuelFormInput withUnitPrice(String text) =>
      _copy(unitPrice: text)._recalcLiters();

  /// This input with the total price set to [text], liters recomputed.
  RefuelFormInput withTotalPrice(String text) =>
      _copy(totalPrice: text)._recalcLiters();

  /// This input with the liters set to [text] by the user, which turns
  /// the auto-compute off.
  RefuelFormInput withLiters(String text) =>
      _copy(liters: text, userEditedLiters: true);

  /// Returns a copy of this input with the given fields replaced.
  ///
  /// The prices and liters are changed through [withUnitPrice],
  /// [withTotalPrice] and [withLiters] instead, so that the auto-compute
  /// runs.
  RefuelFormInput copyWith({
    String? vehicleId,
    DateTime? date,
    String? odometer,
    String? place,
    bool? tankStatusEnabled,
    double? tankStatus,
  }) => _copy(
    vehicleId: vehicleId,
    date: date,
    odometer: odometer,
    place: place,
    tankStatusEnabled: tankStatusEnabled,
    tankStatus: tankStatus,
  );

  RefuelFormInput _recalcLiters() {
    if (userEditedLiters) return this;
    final computed = litersFromTotal(
      totalPrice: parseDecimal(totalPrice),
      unitPrice: parseDecimal(unitPrice),
    );
    return computed == null ? this : _copy(liters: formatDecimal(computed, 2));
  }

  RefuelFormInput _copy({
    String? vehicleId,
    DateTime? date,
    String? unitPrice,
    String? totalPrice,
    String? liters,
    bool? userEditedLiters,
    String? odometer,
    String? place,
    bool? tankStatusEnabled,
    double? tankStatus,
  }) => RefuelFormInput(
    id: id,
    vehicleId: vehicleId ?? this.vehicleId,
    date: date ?? this.date,
    unitPrice: unitPrice ?? this.unitPrice,
    totalPrice: totalPrice ?? this.totalPrice,
    liters: liters ?? this.liters,
    userEditedLiters: userEditedLiters ?? this.userEditedLiters,
    odometer: odometer ?? this.odometer,
    place: place ?? this.place,
    tankStatusEnabled: tankStatusEnabled ?? this.tankStatusEnabled,
    tankStatus: tankStatus ?? this.tankStatus,
  );
}

/// The per-field errors of the refuel form; null means valid.
class const RefuelFormErrors({
  /// No vehicle selected.
  final FieldError? vehicleId,

  /// The unit price is missing, unparsable or not greater than zero.
  final FieldError? unitPrice,

  /// The total price is missing, unparsable or not greater than zero.
  final FieldError? totalPrice,

  /// The liters are missing, unparsable or not greater than zero.
  final FieldError? liters,

  /// The odometer is missing.
  final FieldError? odometer,
}) implements FormErrors {
  @override
  bool get hasErrors =>
      vehicleId != null ||
      unitPrice != null ||
      totalPrice != null ||
      liters != null ||
      odometer != null;

  @override
  bool operator ==(Object other) =>
      other is RefuelFormErrors &&
      other.vehicleId == vehicleId &&
      other.unitPrice == unitPrice &&
      other.totalPrice == totalPrice &&
      other.liters == liters &&
      other.odometer == odometer;

  @override
  int get hashCode =>
      Object.hash(vehicleId, unitPrice, totalPrice, liters, odometer);

  @override
  String toString() =>
      'RefuelFormErrors(vehicleId: $vehicleId, unitPrice: $unitPrice, '
      'totalPrice: $totalPrice, liters: $liters, odometer: $odometer)';
}

/// Validates the refuel form.
///
/// Vehicle, unit price, total price, liters and odometer are required; the
/// prices and liters must be greater than zero (a D4 deviation). Place is
/// saved trimmed, blank as null; the tank level only when enabled. There is
/// no check that price × liters matches the total, nor on the date. The
/// odometer-too-low rule needs the database and is checked on save.
final class RefuelFormValidator
    extends FormValidator<RefuelFormInput, RefuelFormErrors, VehicleRefuel> {
  /// Creates the validator.
  const RefuelFormValidator();

  @override
  RefuelFormErrors get noErrors => const RefuelFormErrors();

  @override
  FormValidation<RefuelFormErrors, VehicleRefuel> validate(
    RefuelFormInput input,
  ) {
    final unitPrice = parseDecimal(input.unitPrice);
    final totalPrice = parseDecimal(input.totalPrice);
    final liters = parseDecimal(input.liters);
    final odometer = parseDigits(input.odometer);
    return outcome(
      RefuelFormErrors(
        vehicleId: requiredTextError(input.vehicleId),
        unitPrice: positiveNumberError(unitPrice),
        totalPrice: positiveNumberError(totalPrice),
        liters: positiveNumberError(liters),
        odometer: odometer == null ? FieldError.required : null,
      ),
      () => VehicleRefuel(
        id: input.id,
        vehicleId: input.vehicleId,
        date: input.date,
        unitPrice: unitPrice!,
        liters: liters!,
        totalPrice: totalPrice!,
        tankStatus: input.tankStatusEnabled ? input.tankStatus.toInt() : null,
        place: trimToNull(input.place),
        odometer: odometer,
      ),
    );
  }
}
