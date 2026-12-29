/// The latest service of one kind done on one vehicle.
///
/// Reminders compare [lastOdometer] plus their km interval with the
/// vehicle's current odometer, and count their time interval from
/// [lastDate].
class const ServiceTypeLastService({
  /// The id of the vehicle.
  required final String vehicleId,

  /// The id of the kind of service.
  required final String vehicleServiceTypeId,

  /// The odometer reading in km at the latest service.
  required final int lastOdometer,

  /// The date of the latest service as a UTC date with no time of day.
  final DateTime? lastDate,

  /// The amount in euro paid for the latest service.
  final double? lastAmount,
}) {
  @override
  bool operator ==(Object other) =>
      other is ServiceTypeLastService &&
      other.vehicleId == vehicleId &&
      other.vehicleServiceTypeId == vehicleServiceTypeId &&
      other.lastOdometer == lastOdometer &&
      other.lastDate == lastDate &&
      other.lastAmount == lastAmount;

  @override
  int get hashCode => Object.hash(
    vehicleId,
    vehicleServiceTypeId,
    lastOdometer,
    lastDate,
    lastAmount,
  );

  @override
  String toString() =>
      'ServiceTypeLastService(vehicleId: $vehicleId, '
      'vehicleServiceTypeId: $vehicleServiceTypeId, '
      'lastOdometer: $lastOdometer, lastDate: $lastDate, '
      'lastAmount: $lastAmount)';
}
