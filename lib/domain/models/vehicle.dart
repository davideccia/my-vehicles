import 'fuel_type.dart';
import 'fuel_unit.dart';

/// A vehicle the user tracks refuels, services and reminders for.
///
/// Mirrors a row of the `vehicles` table. [plateNumber] is unique across
/// vehicles: saving a duplicate fails with a `DuplicatePlateError`.
class const Vehicle({
  /// The UUID v4 identifier, generated app-side.
  required final String id,

  /// The licence plate, unique across vehicles.
  required final String plateNumber,

  /// The manufacturer, e.g. `Fiat`.
  required final String brand,

  /// The model name, e.g. `Punto`.
  required final String model,

  /// The model year.
  required final int year,

  /// The fuel the vehicle runs on.
  required final FuelType fuelType,

  /// The unit refuel quantities are measured in.
  required final FuelUnit fuelUnit,

  /// The purchase date as a UTC date with no time of day, if known.
  final DateTime? purchaseDate,

  /// The odometer reading in km at purchase, if known.
  final int? purchaseOdometer,

  /// The display colour as a `#RRGGBB` hex string.
  ///
  /// Kept as a string, not a colour type, so stored and backed-up data stay
  /// compatible with the Kotlin app.
  final String color = defaultColor,
}) {
  /// The colour given to a vehicle when none is chosen.
  static const defaultColor = '#4CAF50';

  /// Returns a copy of this vehicle with the given fields replaced.
  ///
  /// The nullable fields take a function so they can also be cleared:
  /// `purchaseDate: () => null`.
  Vehicle copyWith({
    String? id,
    String? plateNumber,
    String? brand,
    String? model,
    int? year,
    FuelType? fuelType,
    FuelUnit? fuelUnit,
    DateTime? Function()? purchaseDate,
    int? Function()? purchaseOdometer,
    String? color,
  }) => Vehicle(
    id: id ?? this.id,
    plateNumber: plateNumber ?? this.plateNumber,
    brand: brand ?? this.brand,
    model: model ?? this.model,
    year: year ?? this.year,
    fuelType: fuelType ?? this.fuelType,
    fuelUnit: fuelUnit ?? this.fuelUnit,
    purchaseDate: purchaseDate != null ? purchaseDate() : this.purchaseDate,
    purchaseOdometer: purchaseOdometer != null
        ? purchaseOdometer()
        : this.purchaseOdometer,
    color: color ?? this.color,
  );

  @override
  bool operator ==(Object other) =>
      other is Vehicle &&
      other.id == id &&
      other.plateNumber == plateNumber &&
      other.brand == brand &&
      other.model == model &&
      other.year == year &&
      other.fuelType == fuelType &&
      other.fuelUnit == fuelUnit &&
      other.purchaseDate == purchaseDate &&
      other.purchaseOdometer == purchaseOdometer &&
      other.color == color;

  @override
  int get hashCode => Object.hash(
    id,
    plateNumber,
    brand,
    model,
    year,
    fuelType,
    fuelUnit,
    purchaseDate,
    purchaseOdometer,
    color,
  );

  @override
  String toString() =>
      'Vehicle(id: $id, plateNumber: $plateNumber, brand: $brand, '
      'model: $model, year: $year, fuelType: $fuelType, '
      'fuelUnit: $fuelUnit, purchaseDate: $purchaseDate, '
      'purchaseOdometer: $purchaseOdometer, color: $color)';
}
