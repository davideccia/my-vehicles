/// A refuel of a vehicle.
///
/// Mirrors a row of the `vehicle_refuels` table. Prices are in euro.
class const VehicleRefuel({
  /// The UUID v4 identifier, generated app-side.
  required final String id,

  /// The id of the refuelled vehicle.
  required final String vehicleId,

  /// The refuel date as a UTC date with no time of day.
  required final DateTime date,

  /// The price in euro per unit of fuel.
  required final double unitPrice,

  /// The quantity of fuel, in the vehicle's fuel unit.
  required final double liters,

  /// The amount paid in euro, as entered (not derived from the other fields).
  required final double totalPrice,

  /// The tank level after the refuel, as a percentage from 0 to 100.
  final int? tankStatus,

  /// Where the vehicle was refuelled.
  final String? place,

  /// The odometer reading in km at the refuel.
  final int? odometer,
}) {
  /// Returns a copy of this refuel with the given fields replaced.
  ///
  /// The nullable fields take a function so they can also be cleared:
  /// `place: () => null`.
  VehicleRefuel copyWith({
    String? id,
    String? vehicleId,
    DateTime? date,
    double? unitPrice,
    double? liters,
    double? totalPrice,
    int? Function()? tankStatus,
    String? Function()? place,
    int? Function()? odometer,
  }) => VehicleRefuel(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    date: date ?? this.date,
    unitPrice: unitPrice ?? this.unitPrice,
    liters: liters ?? this.liters,
    totalPrice: totalPrice ?? this.totalPrice,
    tankStatus: tankStatus != null ? tankStatus() : this.tankStatus,
    place: place != null ? place() : this.place,
    odometer: odometer != null ? odometer() : this.odometer,
  );

  @override
  bool operator ==(Object other) =>
      other is VehicleRefuel &&
      other.id == id &&
      other.vehicleId == vehicleId &&
      other.date == date &&
      other.unitPrice == unitPrice &&
      other.liters == liters &&
      other.totalPrice == totalPrice &&
      other.tankStatus == tankStatus &&
      other.place == place &&
      other.odometer == odometer;

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    date,
    unitPrice,
    liters,
    totalPrice,
    tankStatus,
    place,
    odometer,
  );

  @override
  String toString() =>
      'VehicleRefuel(id: $id, vehicleId: $vehicleId, date: $date, '
      'unitPrice: $unitPrice, liters: $liters, totalPrice: $totalPrice, '
      'tankStatus: $tankStatus, place: $place, odometer: $odometer)';
}
