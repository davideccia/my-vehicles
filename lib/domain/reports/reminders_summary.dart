/// Whether any maintenance is due.
library;

import '../models/report_results.dart';
import '../models/report_section.dart';
import '../reminder_progress.dart';
import 'ordering.dart';
import 'report_scope.dart';

/// Overdue and due-soon counts of the reminders in vehicle scope (period
/// ignored, time thresholds counted on the report's `today`) and the
/// non-overdue one with the highest overall [ReminderProgress.progress]
/// (ties: vehicle name, then type label, then id). Empty when the scope has
/// no reminder.
///
/// Each reminder counts once, by its overall [ReminderProgress.status]:
/// the worse of its km and time thresholds.
ReportSection<RemindersSummary> remindersSummarySection(ReportScope scope) {
  if (scope.reminders.isEmpty) return const SectionEmpty();
  var overdue = 0;
  var dueSoon = 0;
  ReminderWithProgress? next;
  for (final reminder in scope.reminders) {
    final progress = scope.reminderTracker.progressFor(reminder);
    switch (progress.status) {
      case ReminderStatus.overdue:
        overdue++;
        continue;
      case ReminderStatus.dueSoon:
        dueSoon++;
      case ReminderStatus.ok:
        break;
    }
    final candidate = ReminderWithProgress(
      reminder: reminder,
      vehicle: scope.vehicle(reminder.vehicleId),
      type: scope.serviceType(reminder.vehicleServiceTypeId),
      progress: progress,
    );
    if (next == null || _compareNext(candidate, next) < 0) next = candidate;
  }
  return SectionReady(
    RemindersSummary(
      overdueCount: overdue,
      dueSoonCount: dueSoon,
      total: scope.reminders.length,
      next: next,
    ),
  );
}

int _compareNext(ReminderWithProgress a, ReminderWithProgress b) {
  final byProgress = b.progress.progress.compareTo(a.progress.progress);
  if (byProgress != 0) return byProgress;
  final byVehicle = compareVehicleNames(a.vehicle, b.vehicle);
  if (byVehicle != 0) return byVehicle;
  final byLabel = (a.type?.label ?? '').compareTo(b.type?.label ?? '');
  return byLabel != 0 ? byLabel : a.reminder.id.compareTo(b.reminder.id);
}
