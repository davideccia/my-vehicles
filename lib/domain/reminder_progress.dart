/// How far a vehicle has gone towards its next service, for odometer
/// reminders.
library;

import 'models/service_type_last_service.dart';
import 'models/vehicle_max_odometer.dart';
import 'models/vehicle_service_reminder.dart';

/// How close a reminder is to its next service; the Reminders screen and
/// the reports reminders summary share it (`docs/06-reports.md` §4.11).
enum ReminderStatus {
  /// Less than [dueSoonThreshold] of the interval driven.
  ok,

  /// At least [dueSoonThreshold] of the interval driven, not yet overdue
  /// ("In scadenza").
  dueSoon,

  /// The recommended odometer has been reached.
  overdue;

  /// The share of the interval from which a reminder is due soon.
  static const double dueSoonThreshold = 0.9;

  /// The status of a reminder at [progress].
  static ReminderStatus of(ReminderProgress progress) {
    if (progress.isOverdue) return overdue;
    if (progress.progress >= dueSoonThreshold) return dueSoon;
    return ok;
  }
}

/// The progress of one reminder: from the last service of its kind towards
/// the recommended odometer of the next one.
class const ReminderProgress({
  /// The vehicle's current reading in km.
  required final int currentOdometer,

  /// The reading in km at the last service of the reminder's kind, 0 when
  /// there is none.
  required final int lastServiceOdometer,

  /// The reading in km at which the next service is due.
  required final int recommendedOdometer,

  /// Whether [currentOdometer] has reached [recommendedOdometer].
  required final bool isOverdue,

  /// The share of the interval already driven, from 0.0 to 1.0.
  required final double progress,
}) {
  /// Computes the progress of a reminder every [every] km on a vehicle at
  /// [currentOdometer] whose last service of that kind was at
  /// [lastServiceOdometer].
  ///
  /// Reaching the recommended odometer exactly counts as overdue. The
  /// progress is clamped to 0..1, and is 1 when [every] is not positive
  /// (bad imported data).
  factory ReminderProgress.compute({
    required int currentOdometer,
    required int lastServiceOdometer,
    required int every,
  }) {
    final recommended = lastServiceOdometer + every;
    return ReminderProgress(
      currentOdometer: currentOdometer,
      lastServiceOdometer: lastServiceOdometer,
      recommendedOdometer: recommended,
      isOverdue: currentOdometer >= recommended,
      progress: every > 0
          ? ((currentOdometer - lastServiceOdometer) / every).clamp(0.0, 1.0)
          : 1.0,
    );
  }

  /// This reminder's status; see [ReminderStatus.of].
  ReminderStatus get status => ReminderStatus.of(this);

  /// The km left before the service is due, 0 once overdue.
  int get remainingKm => isOverdue ? 0 : recommendedOdometer - currentOdometer;

  /// The km driven past the recommended odometer, 0 when not overdue (and
  /// also 0 when it was reached exactly).
  int get overdueByKm => isOverdue ? currentOdometer - recommendedOdometer : 0;

  @override
  bool operator ==(Object other) =>
      other is ReminderProgress &&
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
      'ReminderProgress(currentOdometer: $currentOdometer, '
      'lastServiceOdometer: $lastServiceOdometer, '
      'recommendedOdometer: $recommendedOdometer, isOverdue: $isOverdue, '
      'progress: $progress)';
}

/// The odometer data reminders need, indexed once so each reminder is looked
/// up in constant time.
///
/// A vehicle's current odometer is the higher of its refuel and service
/// maxima, 0 when it has neither. The purchase odometer is deliberately not
/// included, as in the Kotlin app.
class ReminderOdometers {
  /// Indexes the per-vehicle maxima and the last service per (vehicle,
  /// service type). When a list repeats a key, the later entry wins.
  ReminderOdometers({
    required Iterable<VehicleMaxOdometer> maxRefuelOdometers,
    required Iterable<VehicleMaxOdometer> maxServiceOdometers,
    required Iterable<ServiceTypeLastService> lastServices,
  }) : _maxRefuel = {
         for (final m in maxRefuelOdometers) m.vehicleId: m.maxOdometer,
       },
       _maxService = {
         for (final m in maxServiceOdometers) m.vehicleId: m.maxOdometer,
       },
       _lastService = {
         for (final s in lastServices) (s.vehicleId, s.vehicleServiceTypeId): s,
       };

  final Map<String, int> _maxRefuel;
  final Map<String, int> _maxService;
  final Map<(String, String), ServiceTypeLastService> _lastService;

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

  /// The progress of [reminder]; see [ReminderProgress.compute].
  ReminderProgress progressFor(VehicleServiceReminder reminder) =>
      ReminderProgress.compute(
        currentOdometer: currentOdometerFor(reminder.vehicleId),
        lastServiceOdometer: lastServiceFor(reminder)?.lastOdometer ?? 0,
        every: reminder.every,
      );

  /// Whether any of [reminders] is overdue (the reports overdue banner).
  bool anyOverdue(Iterable<VehicleServiceReminder> reminders) =>
      reminders.any((r) => progressFor(r).isOverdue);
}
