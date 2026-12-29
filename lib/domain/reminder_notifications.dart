/// Which overdue service reminders get a local notification at 10:00, and
/// on which days.
///
/// [planReminderNotifications] turns the reminders into a list of
/// [PlannedReminderNotification]s; the data layer formats and schedules
/// their [PlannedReminderNotification.slots], each identified on the
/// device by a [notificationIdFor] id.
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

/// The local hour of every notification slot, 10:00.
const int notificationSlotHour = 10;

/// How many one-shot notifications a time threshold due on a later day
/// gets: its due day and the 6 following days.
const int oneShotDays = 7;

/// The epoch day of the first [notificationSlotHour] slot strictly after
/// [now], read as local wall-clock time: today before 10:00, else
/// tomorrow.
int nextSlotDayAfter(DateTime now) =>
    toEpochDay(now) + (now.hour < notificationSlotHour ? 0 : 1);

/// The notification of one overdue reminder: what it says and the days it
/// fires on.
///
/// A daily repeat can only start on the next 10:00 slot (the platforms
/// keep the time of day and drop the date), so a reminder overdue at the
/// next slot repeats daily from it ([repeatsDaily]), while a time threshold
/// due on a later day gets [oneShotDays] one-shot notifications from its
/// due day. The next plan after the due day turns those into a daily one.
///
/// The text is the same on every slot, so it holds no day counters:
/// [overdueByKm] and [dueDate] say which thresholds are overdue (at least
/// one is set).
class const PlannedReminderNotification({
  /// The id on the device of the daily notification, [notificationIdFor]
  /// of [reminderId].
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

  /// The epoch day of the first slot: the next slot's day when the
  /// reminder is overdue then, else the time threshold's due day.
  required final int firstDay,

  /// Whether the notification repeats daily from [firstDay], the next
  /// slot's day; when `false` it fires once on each of the [oneShotDays]
  /// days from [firstDay].
  required final bool repeatsDaily,
}) {
  /// The notifications to schedule, in day order: one daily repeat with
  /// [notificationId], or the one-shots on [firstDay] and the following
  /// days, the one `offset` days after [firstDay] with id
  /// [notificationIdFor] of `'$reminderId#$offset'`.
  List<({int notificationId, int day})> get slots => repeatsDaily
      ? [(notificationId: notificationId, day: firstDay)]
      : [
          for (var offset = 0; offset < oneShotDays; offset++)
            (
              notificationId: notificationIdFor('$reminderId#$offset'),
              day: firstDay + offset,
            ),
        ];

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
      other.firstDay == firstDay &&
      other.repeatsDaily == repeatsDaily;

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
    repeatsDaily,
  );

  @override
  String toString() =>
      'PlannedReminderNotification(notificationId: $notificationId, '
      'reminderId: $reminderId, vehicleId: $vehicleId, '
      'vehicleBrand: $vehicleBrand, vehicleModel: $vehicleModel, '
      'vehiclePlate: $vehiclePlate, serviceTypeName: $serviceTypeName, '
      'overdueByKm: $overdueByKm, dueDate: $dueDate, firstDay: $firstDay, '
      'repeatsDaily: $repeatsDaily)';
}

/// Plans the notifications of [reminders] on the day of [tracker], whose
/// next 10:00 slot is on [nextSlotDay] (see [nextSlotDayAfter]: the
/// tracker's day or the day after).
///
/// A reminder gets one entry when it is overdue now or when its time
/// threshold falls due later. It repeats daily from [nextSlotDay] when it
/// is overdue at that slot (km overdue now, or time due by that day), else
/// it gets one-shots from its due day; a km-only reminder not yet overdue
/// gets none, as km only change through the app and the plan is
/// recomputed then. Reminders whose vehicle is not in [vehicles] or whose
/// service type is not in [serviceTypes] are skipped.
///
/// The entries are sorted by [PlannedReminderNotification.firstDay], then
/// plate, then service type name.
List<PlannedReminderNotification> planReminderNotifications({
  required ReminderTracker tracker,
  required Iterable<VehicleServiceReminder> reminders,
  required Iterable<Vehicle> vehicles,
  required Iterable<VehicleServiceType> serviceTypes,
  required int nextSlotDay,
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
    final firstDay = switch (dueDay) {
      _ when km?.isOverdue ?? false => nextSlotDay,
      final dueDay? when dueDay <= nextSlotDay => nextSlotDay,
      final dueDay? => dueDay,
      null => null,
    };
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
        repeatsDaily: firstDay == nextSlotDay,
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
