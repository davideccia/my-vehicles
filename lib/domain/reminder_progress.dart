/// How close each maintenance reminder is to its next service, by km, by
/// time, or both.
///
/// [ReminderTracker] is the entry point: build it from the odometer data,
/// the last services, the vehicles and today's date, then ask it for the
/// [ReminderProgress] of each reminder.
///
/// ```dart
/// final tracker = ReminderTracker(
///   maxRefuelOdometers: refuelMaxima,
///   maxServiceOdometers: serviceMaxima,
///   lastServices: lastServices,
///   vehicles: vehicles,
///   today: today(),
/// );
/// final progress = tracker.progressFor(reminder);
/// for (final threshold in progress.thresholds) {
///   switch (threshold) {
///     case KmProgress(:final remainingKm): ...
///     case TimeProgress(:final dueDate, :final daysLeft): ...
///   }
/// }
/// ```
library;

import 'epoch_day.dart';
import 'models/service_type_last_service.dart';
import 'models/vehicle.dart';
import 'models/vehicle_max_odometer.dart';
import 'models/vehicle_service_reminder.dart';

/// How close a reminder, or one of its thresholds, is to its next service;
/// the Reminders screen and the reports reminders summary share it.
///
/// The values are ordered from best to worst, so the worse of two is the
/// one with the higher [index] ([worse]).
enum ReminderStatus {
  /// Less than [dueSoonThreshold] of the interval gone.
  ok,

  /// At least [dueSoonThreshold] of the interval gone, not yet overdue
  /// ("In scadenza").
  dueSoon,

  /// The recommended odometer or the due date has been reached.
  overdue;

  /// The share of the interval from which a reminder is due soon.
  static const double dueSoonThreshold = 0.9;

  /// The status of a threshold at [progress] of its interval, [overdue]
  /// when [isOverdue].
  static ReminderStatus of({
    required double progress,
    required bool isOverdue,
  }) {
    if (isOverdue) return overdue;
    if (progress >= dueSoonThreshold) return dueSoon;
    return ok;
  }

  /// The worse of this status and [other].
  ReminderStatus worse(ReminderStatus other) =>
      other.index > index ? other : this;
}

/// The progress of one threshold of a reminder: [KmProgress] or
/// [TimeProgress].
///
/// Switch on it to show each threshold its own way; [progress], [isOverdue]
/// and [status] are common to both.
sealed class ThresholdProgress {
  /// The share of the interval already gone, from 0.0 to 1.0.
  double get progress;

  /// Whether the threshold has been reached.
  bool get isOverdue;

  /// This threshold's status; see [ReminderStatus.of].
  ReminderStatus get status;
}

/// The progress of a reminder's km threshold: from the last service of its
/// kind towards the recommended odometer of the next one.
final class const KmProgress({
  /// The vehicle's current reading in km.
  required final int currentOdometer,

  /// The reading in km at the last service of the reminder's kind, 0 when
  /// there is none.
  required final int lastServiceOdometer,

  /// The reading in km at which the next service is due.
  required final int recommendedOdometer,

  /// Whether [currentOdometer] has reached [recommendedOdometer].
  @override required final bool isOverdue,

  /// The share of the interval already driven, from 0.0 to 1.0.
  @override required final double progress,
}) implements ThresholdProgress {
  /// Computes the progress of a reminder every [every] km on a vehicle at
  /// [currentOdometer] whose last service of that kind was at
  /// [lastServiceOdometer].
  ///
  /// Reaching the recommended odometer exactly counts as overdue. The
  /// progress is clamped to 0..1, and is 1 when [every] is not positive
  /// (bad imported data).
  factory compute({
    required int currentOdometer,
    required int lastServiceOdometer,
    required int every,
  }) {
    final recommended = lastServiceOdometer + every;
    return KmProgress(
      currentOdometer: currentOdometer,
      lastServiceOdometer: lastServiceOdometer,
      recommendedOdometer: recommended,
      isOverdue: currentOdometer >= recommended,
      progress: every > 0
          ? ((currentOdometer - lastServiceOdometer) / every).clamp(0.0, 1.0)
          : 1.0,
    );
  }

  @override
  ReminderStatus get status =>
      ReminderStatus.of(progress: progress, isOverdue: isOverdue);

  /// The km left before the service is due, 0 once overdue.
  int get remainingKm => isOverdue ? 0 : recommendedOdometer - currentOdometer;

  /// The km driven past the recommended odometer, 0 when not overdue (and
  /// also 0 when it was reached exactly).
  int get overdueByKm => isOverdue ? currentOdometer - recommendedOdometer : 0;

  @override
  bool operator ==(Object other) =>
      other is KmProgress &&
      other.currentOdometer == currentOdometer &&
      other.lastServiceOdometer == lastServiceOdometer &&
      other.recommendedOdometer == recommendedOdometer &&
      other.isOverdue == isOverdue &&
      other.progress == progress;

  @override
  int get hashCode => Object.hash(
    currentOdometer,
    lastServiceOdometer,
    recommendedOdometer,
    isOverdue,
    progress,
  );

  @override
  String toString() =>
      'KmProgress(currentOdometer: $currentOdometer, '
      'lastServiceOdometer: $lastServiceOdometer, '
      'recommendedOdometer: $recommendedOdometer, isOverdue: $isOverdue, '
      'progress: $progress)';
}

/// The progress of a reminder's time threshold: from its anchor date
/// towards the due date of the next service.
///
/// Every date is a UTC date with no time of day; [today] is an epoch day
/// (see `epoch_day.dart`).
final class const TimeProgress({
  /// The day the interval counts from: the last service of the reminder's
  /// kind, else the vehicle's purchase, else the reminder's creation.
  required final DateTime anchorDate,

  /// The day the next service is due: [anchorDate] plus the interval on
  /// the calendar.
  required final DateTime dueDate,

  /// The epoch day the progress is computed for.
  required final int today,
}) implements ThresholdProgress {
  /// Computes the progress of a reminder every [interval] counted from
  /// [anchorDate], on epoch day [today].
  ///
  /// Days are added as such; months and years move on the calendar and
  /// clamp to the end of a shorter month (31 January + 1 month is the last
  /// day of February, 29 February + 1 year is 28 February).
  factory compute({
    required DateTime anchorDate,
    required ReminderInterval interval,
    required int today,
  }) {
    final anchor = dateOnly(anchorDate);
    return TimeProgress(
      anchorDate: anchor,
      dueDate: _addInterval(anchor, interval),
      today: today,
    );
  }

  int get _anchorDay => toEpochDay(anchorDate);

  int get _dueDay => toEpochDay(dueDate);

  /// Whether [today] has reached [dueDate]: the due day itself is overdue.
  @override
  bool get isOverdue => today >= _dueDay;

  /// The share of the interval's days already gone, from 0.0 to 1.0 (0
  /// before [anchorDate]).
  @override
  double get progress {
    final length = _dueDay - _anchorDay;
    return length > 0 ? ((today - _anchorDay) / length).clamp(0.0, 1.0) : 1.0;
  }

  @override
  ReminderStatus get status =>
      ReminderStatus.of(progress: progress, isOverdue: isOverdue);

  /// The days left before [dueDate], 0 once overdue.
  int get daysLeft => isOverdue ? 0 : _dueDay - today;

  /// The days gone since [dueDate], 0 when not overdue (and also 0 on the
  /// due day itself).
  int get overdueByDays => isOverdue ? today - _dueDay : 0;

  @override
  bool operator ==(Object other) =>
      other is TimeProgress &&
      other.anchorDate == anchorDate &&
      other.dueDate == dueDate &&
      other.today == today;

  @override
  int get hashCode => Object.hash(anchorDate, dueDate, today);

  @override
  String toString() =>
      'TimeProgress(anchorDate: $anchorDate, dueDate: $dueDate, '
      'today: $today)';
}

/// The progress of one reminder: one entry per active threshold and an
/// overall urgency.
///
/// With both thresholds the reminder is due at whichever comes first:
/// [progress] is the higher of the two and [status] the worse. Sorting,
/// badges, banners and the reports use these overall values.
class const ReminderProgress({
  /// The km threshold's progress, null for a time-only reminder.
  final KmProgress? km,

  /// The time threshold's progress, null for a km-only reminder.
  final TimeProgress? time,
}) {
  /// The active thresholds, km first: one or two entries (none only for a
  /// reminder with neither threshold, which the app never stores).
  List<ThresholdProgress> get thresholds => [?km, ?time];

  /// The highest share of an interval gone, from 0.0 to 1.0; 0 with no
  /// threshold.
  double get progress => thresholds.fold(
    0.0,
    (highest, t) => t.progress > highest ? t.progress : highest,
  );

  /// The worst status of the thresholds; [ReminderStatus.ok] with none.
  ReminderStatus get status =>
      thresholds.fold(ReminderStatus.ok, (worst, t) => worst.worse(t.status));

  /// Whether any threshold has been reached.
  bool get isOverdue => status == ReminderStatus.overdue;

  @override
  bool operator ==(Object other) =>
      other is ReminderProgress && other.km == km && other.time == time;

  @override
  int get hashCode => Object.hash(km, time);

  @override
  String toString() => 'ReminderProgress(km: $km, time: $time)';
}

/// The data reminders need on one day, indexed once so each reminder is
/// looked up in constant time.
///
/// A vehicle's current odometer is the higher of its refuel and service
/// maxima, 0 when it has neither. The purchase odometer is deliberately not
/// included, as in the Kotlin app.
///
/// The km threshold counts from the odometer of the last service of the
/// reminder's kind (0 when none). The time threshold counts from the date
/// of that service; without one (or without its date), from the vehicle's
/// purchase date; without that either, from the reminder's creation day.
class ReminderTracker {
  /// Indexes the per-vehicle maxima, the last service per (vehicle,
  /// service type) and the [vehicles]' purchase dates, for epoch day
  /// [today]. When a list repeats a key, the later entry wins.
  ReminderTracker({
    required Iterable<VehicleMaxOdometer> maxRefuelOdometers,
    required Iterable<VehicleMaxOdometer> maxServiceOdometers,
    required Iterable<ServiceTypeLastService> lastServices,
    required Iterable<Vehicle> vehicles,
    required this.today,
  }) : _maxRefuel = {
         for (final m in maxRefuelOdometers) m.vehicleId: m.maxOdometer,
       },
       _maxService = {
         for (final m in maxServiceOdometers) m.vehicleId: m.maxOdometer,
       },
       _lastService = {
         for (final s in lastServices) (s.vehicleId, s.vehicleServiceTypeId): s,
       },
       _purchaseDate = {for (final v in vehicles) v.id: ?v.purchaseDate};

  /// The epoch day every time threshold is computed for.
  final int today;

  final Map<String, int> _maxRefuel;
  final Map<String, int> _maxService;
  final Map<(String, String), ServiceTypeLastService> _lastService;
  final Map<String, DateTime> _purchaseDate;

  /// The current odometer of vehicle [vehicleId]: the higher of its refuel
  /// and service maxima, 0 when it has neither.
  int currentOdometerFor(String vehicleId) {
    final refuel = _maxRefuel[vehicleId] ?? 0;
    final service = _maxService[vehicleId] ?? 0;
    return refuel > service ? refuel : service;
  }

  /// The latest service of [reminder]'s kind on its vehicle, if any.
  ServiceTypeLastService? lastServiceFor(VehicleServiceReminder reminder) =>
      _lastService[(reminder.vehicleId, reminder.vehicleServiceTypeId)];

  /// The progress of each threshold of [reminder] and the overall one.
  ReminderProgress progressFor(VehicleServiceReminder reminder) {
    final last = lastServiceFor(reminder);
    return ReminderProgress(
      km: switch (reminder.every) {
        final every? => KmProgress.compute(
          currentOdometer: currentOdometerFor(reminder.vehicleId),
          lastServiceOdometer: last?.lastOdometer ?? 0,
          every: every,
        ),
        null => null,
      },
      time: switch (reminder.interval) {
        final interval? => TimeProgress.compute(
          anchorDate:
              last?.lastDate ??
              _purchaseDate[reminder.vehicleId] ??
              reminder.createdAt,
          interval: interval,
          today: today,
        ),
        null => null,
      },
    );
  }

  /// Whether any of [reminders] is overdue (the overdue banners).
  bool anyOverdue(Iterable<VehicleServiceReminder> reminders) =>
      reminders.any((r) => progressFor(r).isOverdue);
}

DateTime _addInterval(DateTime date, ReminderInterval interval) =>
    switch (interval) {
      ReminderInterval(unit: IntervalUnit.days, :final value) => fromEpochDay(
        toEpochDay(date) + value,
      ),
      ReminderInterval(unit: IntervalUnit.months, :final value) => _addMonths(
        date,
        value,
      ),
      ReminderInterval(unit: IntervalUnit.years, :final value) => _addMonths(
        date,
        value * 12,
      ),
    };

DateTime _addMonths(DateTime date, int months) {
  // DateTime.utc normalises a month past 12 into the next years; day 0 of
  // the following month is the last day of the target one.
  final lastDay = DateTime.utc(date.year, date.month + months + 1, 0).day;
  return DateTime.utc(
    date.year,
    date.month + months,
    date.day < lastDay ? date.day : lastDay,
  );
}
