/// Which overdue service reminders get a daily local notification, and
/// from which day.
///
/// [planReminderNotifications] turns the reminders into a list of
/// [PlannedReminderNotification]s; the data layer formats and schedules
/// them. Each one is identified on the device by [notificationIdFor] of
/// its reminder.
library;

import 'dart:convert';

import 'epoch_day.dart';
import 'models/vehicle.dart';
import 'models/vehicle_service_reminder.dart';
import 'models/vehicle_service_type.dart';
import 'reminder_progress.dart';

const int _fnvOffsetBasis = 0x811c9dc5;
const int _mask32 = 0xffffffff;
const int _mask31 = 0x7fffffff;

/// The notification id of the reminder with [reminderId]: a stable int in
/// 0..0x7fffffff, as the platform notification APIs need.
///
/// It is the 32-bit FNV-1a hash of the UTF-8 bytes of [reminderId] with the
/// top bit cleared, so the same reminder always gets the same id and a
/// rescheduled notification replaces its previous one. Two reminders
/// collide with odds of about n² / 2³² for n reminders (about 1 in 400,000
/// for 100 reminders); a collision only makes one notification replace the
/// other.
int notificationIdFor(String reminderId) {
  var hash = _fnvOffsetBasis;
  for (final byte in utf8.encode(reminderId)) {
    hash ^= byte;
    // hash * 0x01000193 (the FNV prime) split as hash * 0x193 + hash << 24,
    // so no intermediate value exceeds 2^53 (exact on the web too).
    hash = (hash * 0x193 + ((hash << 24) & _mask32)) & _mask32;
  }
  return hash & _mask31;
}

/// The daily notification of one overdue reminder: what it says and the
/// day it first fires.
///
/// The text is fixed for as long as the notification repeats, so it holds
/// no day counters: [overdueByKm] and [dueDate] say which thresholds are
/// overdue (at least one is set).
class const PlannedReminderNotification({
  /// The id on the device, [notificationIdFor] of [reminderId].
  required final int notificationId,

  /// The id of the reminder.
  required final String reminderId,

  /// The id of the reminder's vehicle (where a tap leads).
  required final String vehicleId,

  /// The vehicle's manufacturer, e.g. `Fiat`.
  required final String vehicleBrand,

  /// The vehicle's model name, e.g. `Panda`.
  required final String vehicleModel,

  /// The vehicle's licence plate.
  required final String vehiclePlate,

  /// The label of the reminder's service type, e.g. `Tagliando`.
  required final String serviceTypeName,

  /// The km driven past the recommended odometer, set when the km
  /// threshold is overdue on the day of the plan (0 when reached exactly).
  final int? overdueByKm,

  /// The due date of the time threshold, a UTC date with no time of day;
  /// set when that threshold is overdue on [firstDay].
  final DateTime? dueDate,

  /// The epoch day of the first daily slot: the day of the plan when the
  /// reminder is already overdue, else the time threshold's due day.
  ///
  /// The scheduler moves it to the next day when that day's slot has
  /// already passed.
  required final int firstDay,
}) {
  @override
  bool operator ==(Object other) =>
      other is PlannedReminderNotification &&
      other.notificationId == notificationId &&
      other.reminderId == reminderId &&
      other.vehicleId == vehicleId &&
      other.vehicleBrand == vehicleBrand &&
      other.vehicleModel == vehicleModel &&
      other.vehiclePlate == vehiclePlate &&
      other.serviceTypeName == serviceTypeName &&
      other.overdueByKm == overdueByKm &&
      other.dueDate == dueDate &&
      other.firstDay == firstDay;

  @override
  int get hashCode => Object.hash(
    notificationId,
    reminderId,
    vehicleId,
    vehicleBrand,
    vehicleModel,
    vehiclePlate,
    serviceTypeName,
    overdueByKm,
    dueDate,
    firstDay,
  );

  @override
  String toString() =>
      'PlannedReminderNotification(notificationId: $notificationId, '
      'reminderId: $reminderId, vehicleId: $vehicleId, '
      'vehicleBrand: $vehicleBrand, vehicleModel: $vehicleModel, '
      'vehiclePlate: $vehiclePlate, serviceTypeName: $serviceTypeName, '
      'overdueByKm: $overdueByKm, dueDate: $dueDate, firstDay: $firstDay)';
}

/// Plans the notifications of [reminders] on the day of [tracker].
///
/// A reminder gets one entry when it is overdue now (from today) or when
/// its time threshold falls due later (from its due day); a km-only
/// reminder not yet overdue gets none, as km only change through the app
/// and the plan is recomputed then. Reminders whose vehicle is not in
/// [vehicles] or whose service type is not in [serviceTypes] are skipped.
///
/// The entries are sorted by [PlannedReminderNotification.firstDay], then
/// plate, then service type name.
List<PlannedReminderNotification> planReminderNotifications({
  required ReminderTracker tracker,
  required Iterable<VehicleServiceReminder> reminders,
  required Iterable<Vehicle> vehicles,
  required Iterable<VehicleServiceType> serviceTypes,
}) {
  final vehiclesById = {for (final v in vehicles) v.id: v};
  final typesById = {for (final t in serviceTypes) t.id: t};
  final planned = <PlannedReminderNotification>[];
  for (final reminder in reminders) {
    final vehicle = vehiclesById[reminder.vehicleId];
    final type = typesById[reminder.vehicleServiceTypeId];
    if (vehicle == null || type == null) continue;

    final ReminderProgress(:km, :time) = tracker.progressFor(reminder);
    final dueDay = time == null ? null : toEpochDay(time.dueDate);
    final firstDay = (km?.isOverdue ?? false) || (time?.isOverdue ?? false)
        ? tracker.today
        : dueDay;
    if (firstDay == null) continue;

    planned.add(
      PlannedReminderNotification(
        notificationId: notificationIdFor(reminder.id),
        reminderId: reminder.id,
        vehicleId: vehicle.id,
        vehicleBrand: vehicle.brand,
        vehicleModel: vehicle.model,
        vehiclePlate: vehicle.plateNumber,
        serviceTypeName: type.label,
        overdueByKm: km != null && km.isOverdue ? km.overdueByKm : null,
        dueDate: dueDay != null && dueDay <= firstDay ? time!.dueDate : null,
        firstDay: firstDay,
      ),
    );
  }
  return planned..sort(
    (a, b) => switch (a.firstDay.compareTo(b.firstDay)) {
      0 => switch (a.vehiclePlate.compareTo(b.vehiclePlate)) {
        0 => a.serviceTypeName.compareTo(b.serviceTypeName),
        final byPlate => byPlate,
      },
      final byDay => byDay,
    },
  );
}
