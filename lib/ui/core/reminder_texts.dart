/// The texts of a reminder's thresholds, shared by the reminder cards and
/// the reports summary.
library;

import '../../domain/epoch_day.dart';
import '../../domain/models/vehicle_service_reminder.dart';
import '../../domain/reminder_progress.dart';
import 'l10n/l10n.dart';

/// How far [threshold] is from its service: "Mancano 3.200 km" / "Scaduto
/// di 210 km" for km; for time "Mancano 40 giorni" / "Mancano 3 mesi",
/// "Scade oggi" on the due day, "Scaduto da 5 giorni" / "Scaduto da 2 mesi"
/// after it.
///
/// Time counts in days while fewer than 2 whole calendar months separate
/// today and the due date, in whole calendar months from 2 on (31 January
/// to 30 March is 58 days, to 31 March is 2 months); the due date itself is
/// shown next to it.
String thresholdDistanceText(
  AppLocalizations l10n,
  ThresholdProgress threshold,
) => switch (threshold) {
  KmProgress(isOverdue: true, :final overdueByKm) => l10n.reminderOverdueBy(
    overdueByKm,
  ),
  KmProgress(:final remainingKm) => l10n.reminderRemaining(remainingKm),
  TimeProgress(isOverdue: true, overdueByDays: 0) => l10n.reminderDueToday,
  TimeProgress(
    isOverdue: true,
    :final overdueByDays,
    :final dueDate,
    :final today,
  ) =>
    switch (_wholeMonths(dueDate, fromEpochDay(today))) {
      final months when months >= _monthsFrom => l10n.reminderOverdueByMonths(
        months,
      ),
      _ => l10n.reminderOverdueByDays(overdueByDays),
    },
  TimeProgress(:final daysLeft, :final dueDate, :final today) =>
    switch (_wholeMonths(fromEpochDay(today), dueDate)) {
      final months when months >= _monthsFrom => l10n.reminderMonthsLeft(
        months,
      ),
      _ => l10n.reminderDaysLeft(daysLeft),
    },
};

/// From how many whole months a time distance is told in months.
const int _monthsFrom = 2;

/// The whole calendar months from [from] to [to] (not before [from]).
int _wholeMonths(DateTime from, DateTime to) {
  final months = (to.year - from.year) * 12 + to.month - from.month;
  return to.day < from.day ? months - 1 : months;
}

/// [interval] as a plural-aware amount: "1 anno", "6 mesi", "90 giorni".
String reminderIntervalText(AppLocalizations l10n, ReminderInterval interval) =>
    switch (interval.unit) {
      IntervalUnit.days => l10n.reminderIntervalDays(interval.value),
      IntervalUnit.months => l10n.reminderIntervalMonths(interval.value),
      IntervalUnit.years => l10n.reminderIntervalYears(interval.value),
    };

/// How often [reminder] repeats: "Ogni 15.000 km", "Ogni 2 anni" or, with
/// both thresholds, "Ogni 15.000 km o 1 anno".
String reminderEveryText(
  AppLocalizations l10n,
  VehicleServiceReminder reminder,
) => switch ((reminder.every, reminder.interval)) {
  (final km?, final interval?) => l10n.reminderEveryKmOrInterval(
    km,
    reminderIntervalText(l10n, interval),
  ),
  (final km?, null) => l10n.reminderEveryKm(km),
  (null, final interval?) => l10n.reminderEveryInterval(
    reminderIntervalText(l10n, interval),
  ),
  // Never stored: a reminder has at least one threshold.
  (null, null) => '',
};

/// The threshold that makes [progress] urgent: the most advanced one (so
/// also the one with the worse status), km on a tie; null with none.
ThresholdProgress? urgentThreshold(ReminderProgress progress) =>
    progress.thresholds.fold<ThresholdProgress?>(
      null,
      (urgent, t) =>
          urgent == null || t.progress > urgent.progress ? t : urgent,
    );
