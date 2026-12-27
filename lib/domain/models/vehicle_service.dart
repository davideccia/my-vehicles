/// A service (maintenance job) done on a vehicle.
///
/// Mirrors a row of the `vehicle_services` table.
class const VehicleService({
  /// The UUID v4 identifier, generated app-side.
  required final String id,

  /// The id of the serviced vehicle.
  required final String vehicleId,

  /// The id of the kind of service, a `VehicleServiceType`.
  required final String vehicleServiceTypeId,

  /// The service date as a UTC date with no time of day.
  required final DateTime date,

  /// The amount paid in euro.
  required final double amount,

  /// Where the service was done.
  final String? place,

  /// Free-text notes.
  final String? notes,

  /// The odometer reading in km at the service.
  final int? odometer,
}) {
  /// Returns a copy of this service with the given fields replaced.
  ///
  /// The nullable fields take a function so they can also be cleared:
  /// `notes: () => null`.
  VehicleService copyWith({
    String? id,
    String? vehicleId,
    String? vehicleServiceTypeId,
    DateTime? date,
    double? amount,
    String? Function()? place,
    String? Function()? notes,
    int? Function()? odometer,
  }) => VehicleService(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    vehicleServiceTypeId: vehicleServiceTypeId ?? this.vehicleServiceTypeId,
    date: date ?? this.date,
    amount: amount ?? this.amount,
    place: place != null ? place() : this.place,
    notes: notes != null ? notes() : this.notes,
    odometer: odometer != null ? odometer() : this.odometer,
  );

  @override
  bool operator ==(Object other) =>
      other is VehicleService &&
      other.id == id &&
      other.vehicleId == vehicleId &&
      other.vehicleServiceTypeId == vehicleServiceTypeId &&
      other.date == date &&
      other.amount == amount &&
      other.place == place &&
      other.notes == notes &&
      other.odometer == odometer;

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    vehicleServiceTypeId,
    date,
    amount,
    place,
    notes,
    odometer,
  );

  @override
  String toString() =>
      'VehicleService(id: $id, vehicleId: $vehicleId, '
      'vehicleServiceTypeId: $vehicleServiceTypeId, date: $date, '
      'amount: $amount, place: $place, notes: $notes, odometer: $odometer)';
}
