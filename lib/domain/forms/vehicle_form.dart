import '../models/fuel_type.dart';
import '../models/fuel_unit.dart';
import '../models/vehicle.dart';
import 'form_validation.dart';

/// The plate text as the plate field shows it while typing: uppercased.
String normalizePlateInput(String text) => text.toUpperCase();

/// The raw input of the vehicle form.
class const VehicleFormInput({
  /// The id of the edited vehicle, or empty for a new one.
  final String id = '',

  /// The plate, as typed.
  final String plateNumber = '',

  /// The brand, as typed.
  final String brand = '',

  /// The model, as typed.
  final String model = '',

  /// The model year, as typed.
  final String year = '',

  /// The selected fuel type.
  final FuelType fuelType = FuelType.petrol,

  /// The selected fuel unit.
  final FuelUnit fuelUnit = FuelUnit.liters,

  /// The odometer in km at purchase, as typed. Required in the form even
  /// though the stored field is nullable.
  final String purchaseOdometer = '',

  /// The picked purchase date, if any.
  final DateTime? purchaseDate,

  /// The picked `#RRGGBB` colour; defaults to the first entry of
  /// `kVehicleColorPalette`.
  final String color = '#FFFFFF',
}) {
  /// The input prefilled from an [existing] vehicle, for editing it.
  factory VehicleFormInput.fromVehicle(Vehicle existing) => VehicleFormInput(
    id: existing.id,
    plateNumber: existing.plateNumber,
    brand: existing.brand,
    model: existing.model,
    year: existing.year.toString(),
    fuelType: existing.fuelType,
    fuelUnit: existing.fuelUnit,
    purchaseOdometer: existing.purchaseOdometer?.toString() ?? '',
    purchaseDate: existing.purchaseDate,
    color: existing.color,
  );

  /// Returns a copy of this input with the given fields replaced.
  ///
  /// [purchaseDate] takes a function so it can also be cleared:
  /// `purchaseDate: () => null`.
  VehicleFormInput copyWith({
    String? plateNumber,
    String? brand,
    String? model,
    String? year,
    FuelType? fuelType,
    FuelUnit? fuelUnit,
    String? purchaseOdometer,
    DateTime? Function()? purchaseDate,
    String? color,
  }) => VehicleFormInput(
    id: id,
    plateNumber: plateNumber ?? this.plateNumber,
    brand: brand ?? this.brand,
    model: model ?? this.model,
    year: year ?? this.year,
    fuelType: fuelType ?? this.fuelType,
    fuelUnit: fuelUnit ?? this.fuelUnit,
    purchaseOdometer: purchaseOdometer ?? this.purchaseOdometer,
    purchaseDate: purchaseDate != null ? purchaseDate() : this.purchaseDate,
    color: color ?? this.color,
  );
}

/// The per-field errors of the vehicle form; null means valid.
class const VehicleFormErrors({
  /// The plate is blank.
  final FieldError? plateNumber,

  /// The brand is blank.
  final FieldError? brand,

  /// The model is blank.
  final FieldError? model,

  /// The year is missing or out of range: always [FieldError.invalidYear].
  final FieldError? year,

  /// The purchase odometer is missing.
  final FieldError? purchaseOdometer,
}) implements FormErrors {
  @override
  bool get hasErrors =>
      plateNumber != null ||
      brand != null ||
      model != null ||
      year != null ||
      purchaseOdometer != null;

  @override
  bool operator ==(Object other) =>
      other is VehicleFormErrors &&
      other.plateNumber == plateNumber &&
      other.brand == brand &&
      other.model == model &&
      other.year == year &&
      other.purchaseOdometer == purchaseOdometer;

  @override
  int get hashCode =>
      Object.hash(plateNumber, brand, model, year, purchaseOdometer);

  @override
  String toString() =>
      'VehicleFormErrors(plateNumber: $plateNumber, brand: $brand, '
      'model: $model, year: $year, purchaseOdometer: $purchaseOdometer)';
}

/// Validates the vehicle form.
///
/// Plate, brand and model must not be blank and are saved trimmed, the
/// plate also uppercased. The year must be within [minYear] and the
/// current year + 1 (a D4 deviation: the Kotlin app accepted any integer).
/// The purchase odometer is required. Plate uniqueness is not checked
/// here: the repository reports a duplicate on save.
final class VehicleFormValidator
    extends FormValidator<VehicleFormInput, VehicleFormErrors, Vehicle> {
  /// Creates the validator; `now` gives the current year, for tests.
  const VehicleFormValidator({this._now = DateTime.now});

  /// The earliest accepted model year: that of the first automobile.
  static const minYear = 1886;

  final DateTime Function() _now;

  @override
  VehicleFormErrors get noErrors => const VehicleFormErrors();

  @override
  FormValidation<VehicleFormErrors, Vehicle> validate(VehicleFormInput input) {
    final maxYear = _now().year + 1;
    final year = switch (parseDigits(input.year)) {
      final y? when y >= minYear && y <= maxYear => y,
      _ => null,
    };
    final purchaseOdometer = parseDigits(input.purchaseOdometer);
    return outcome(
      VehicleFormErrors(
        plateNumber: requiredTextError(input.plateNumber),
        brand: requiredTextError(input.brand),
        model: requiredTextError(input.model),
        year: year == null ? FieldError.invalidYear : null,
        purchaseOdometer: purchaseOdometer == null ? FieldError.required : null,
      ),
      () => Vehicle(
        id: input.id,
        plateNumber: normalizePlateInput(input.plateNumber.trim()),
        brand: input.brand.trim(),
        model: input.model.trim(),
        year: year!,
        fuelType: input.fuelType,
        fuelUnit: input.fuelUnit,
        purchaseDate: input.purchaseDate,
        purchaseOdometer: purchaseOdometer,
        color: input.color,
      ),
    );
  }
}
