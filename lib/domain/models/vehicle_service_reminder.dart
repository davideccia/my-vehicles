/// A reminder to repeat a kind of service on a vehicle every [every] km.
///
/// Mirrors a row of the `vehicle_service_reminders` table. Several reminders
/// may share the same vehicle and service type.
class const VehicleServiceReminder({
  /// The UUID v4 identifier, generated app-side.
  required final String id,

  /// The id of the vehicle the reminder is for.
  required final String vehicleId,

  /// The id of the kind of service to repeat, a `VehicleServiceType`.
  required final String vehicleServiceTypeId,

  /// The interval in km between two services; greater than zero.
  required final int every,
}) {
  /// Returns a copy of this reminder with the given fields replaced.
  VehicleServiceReminder copyWith({
    String? id,
    String? vehicleId,
    String? vehicleServiceTypeId,
    int? every,
  }) => VehicleServiceReminder(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    vehicleServiceTypeId: vehicleServiceTypeId ?? this.vehicleServiceTypeId,
    every: every ?? this.every,
  );

  @override
  bool operator ==(Object other) =>
      other is VehicleServiceReminder &&
      other.id == id &&
      other.vehicleId == vehicleId &&
      other.vehicleServiceTypeId == vehicleServiceTypeId &&
      other.every == every;

  @override
  int get hashCode => Object.hash(id, vehicleId, vehicleServiceTypeId, every);

  @override
  String toString() =>
      'VehicleServiceReminder(id: $id, vehicleId: $vehicleId, '
      'vehicleServiceTypeId: $vehicleServiceTypeId, every: $every)';
}
