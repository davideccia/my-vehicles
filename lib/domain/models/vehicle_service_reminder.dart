import 'interval_unit.dart';

export 'interval_unit.dart';

/// A calendar interval of a reminder: every [value] [unit]s.
class const ReminderInterval({
  /// How many [unit]s; greater than zero.
  required final int value,

  /// The calendar unit.
  required final IntervalUnit unit,
}) {
  @override
  bool operator ==(Object other) =>
      other is ReminderInterval && other.value == value && other.unit == unit;

  @override
  int get hashCode => Object.hash(value, unit);

  @override
  String toString() => 'ReminderInterval($value ${unit.name})';
}

const Object _unset = Object();

/// A reminder to repeat a kind of service on a vehicle every [every] km,
/// every [interval] of time, or both (due at whichever comes first).
///
/// Mirrors a row of the `vehicle_service_reminders` table (`every`,
/// `interval_value`, `interval_unit`, `created_at`). At least one of
/// [every] and [interval] is set. Several reminders may share the same
/// vehicle and service type.
class const VehicleServiceReminder({
  /// The UUID v4 identifier, generated app-side.
  required final String id,

  /// The id of the vehicle the reminder is for.
  required final String vehicleId,

  /// The id of the kind of service to repeat, a `VehicleServiceType`.
  required final String vehicleServiceTypeId,

  /// The interval in km between two services, greater than zero; null for
  /// a time-only reminder.
  final int? every,

  /// The calendar interval between two services; null for a km-only
  /// reminder.
  final ReminderInterval? interval,

  /// The day the reminder was created, as a UTC date with no time of day.
  ///
  /// The anchor of [interval] when the vehicle has neither a service of
  /// this kind nor a purchase date. Editing a reminder keeps it.
  required final DateTime createdAt,
}) {
  /// Returns a copy of this reminder with the given fields replaced; pass
  /// null to [every] or [interval] to clear it.
  VehicleServiceReminder copyWith({
    String? id,
    String? vehicleId,
    String? vehicleServiceTypeId,
    Object? every = _unset,
    Object? interval = _unset,
    DateTime? createdAt,
  }) => VehicleServiceReminder(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    vehicleServiceTypeId: vehicleServiceTypeId ?? this.vehicleServiceTypeId,
    every: identical(every, _unset) ? this.every : every as int?,
    interval: identical(interval, _unset)
        ? this.interval
        : interval as ReminderInterval?,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  bool operator ==(Object other) =>
      other is VehicleServiceReminder &&
      other.id == id &&
      other.vehicleId == vehicleId &&
      other.vehicleServiceTypeId == vehicleServiceTypeId &&
      other.every == every &&
      other.interval == interval &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    vehicleServiceTypeId,
    every,
    interval,
    createdAt,
  );

  @override
  String toString() =>
      'VehicleServiceReminder(id: $id, vehicleId: $vehicleId, '
      'vehicleServiceTypeId: $vehicleServiceTypeId, every: $every, '
      'interval: $interval, createdAt: $createdAt)';
}
