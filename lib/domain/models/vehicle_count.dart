/// The number of records (refuels or services) belonging to a vehicle.
class const VehicleCount({
  /// The id of the vehicle.
  required final String vehicleId,

  /// The number of records.
  required final int count,
}) {
  @override
  bool operator ==(Object other) =>
      other is VehicleCount &&
      other.vehicleId == vehicleId &&
      other.count == count;

  @override
  int get hashCode => Object.hash(vehicleId, count);

  @override
  String toString() => 'VehicleCount(vehicleId: $vehicleId, count: $count)';
}
