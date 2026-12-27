/// The highest odometer reading recorded for a vehicle.
class const VehicleMaxOdometer({
  /// The id of the vehicle.
  required final String vehicleId,

  /// The highest reading in km.
  required final int maxOdometer,
}) {
  @override
  bool operator ==(Object other) =>
      other is VehicleMaxOdometer &&
      other.vehicleId == vehicleId &&
      other.maxOdometer == maxOdometer;

  @override
  int get hashCode => Object.hash(vehicleId, maxOdometer);

  @override
  String toString() =>
      'VehicleMaxOdometer(vehicleId: $vehicleId, maxOdometer: $maxOdometer)';
}
