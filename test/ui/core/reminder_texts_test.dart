import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/reminder_progress.dart';
import 'package:my_vehicles/l10n/app_localizations.dart';
import 'package:my_vehicles/ui/core/reminder_texts.dart';

final _it = lookupAppLocalizations(const Locale('it'));
final _en = lookupAppLocalizations(const Locale('en'));

/// A time threshold due on [due], seen on [today] (anchor a year before).
TimeProgress _time(DateTime today, DateTime due) => TimeProgress(
  anchorDate: DateTime.utc(due.year - 1, due.month, due.day),
  dueDate: due,
  today: toEpochDay(today),
);

KmProgress _km(int current, {int every = 15000}) => KmProgress.compute(
  currentOdometer: current,
  lastServiceOdometer: 0,
  every: every,
);

VehicleServiceReminder _reminder({int? every, ReminderInterval? interval}) =>
    VehicleServiceReminder(
      id: 'r',
      vehicleId: 'v',
      vehicleServiceTypeId: 't',
      every: every,
      interval: interval,
      createdAt: DateTime.utc(2025),
    );

void main() {
  final jan31 = DateTime.utc(2025, 1, 31);

  group('thresholdDistanceText', () {
    test('km: remaining or overdue by, grouped', () {
      expect(thresholdDistanceText(_it, _km(11800)), 'Mancano 3.200 km');
      expect(thresholdDistanceText(_it, _km(15210)), 'Scaduto di 210 km');
      expect(thresholdDistanceText(_en, _km(11800)), '3,200 km remaining');
    });

    test('time: days while fewer than 2 whole months are left', () {
      final tomorrow = _time(jan31, DateTime.utc(2025, 2));
      expect(thresholdDistanceText(_it, tomorrow), 'Manca 1 giorno');
      expect(thresholdDistanceText(_en, tomorrow), '1 day remaining');
      // 31 January to 30 March: 1 whole month and 30 days.
      expect(
        thresholdDistanceText(_it, _time(jan31, DateTime.utc(2025, 3, 30))),
        'Mancano 58 giorni',
      );
    });

    test('time: whole calendar months from 2 months on', () {
      expect(
        thresholdDistanceText(_it, _time(jan31, DateTime.utc(2025, 3, 31))),
        'Mancano 2 mesi',
      );
      expect(
        thresholdDistanceText(_en, _time(jan31, DateTime.utc(2026, 1, 15))),
        '11 months remaining',
      );
    });

    test('time: due today, then overdue by days, then by months', () {
      expect(thresholdDistanceText(_it, _time(jan31, jan31)), 'Scade oggi');
      expect(thresholdDistanceText(_en, _time(jan31, jan31)), 'Due today');
      expect(
        thresholdDistanceText(_it, _time(jan31, DateTime.utc(2025, 1, 26))),
        'Scaduto da 5 giorni',
      );
      expect(
        thresholdDistanceText(_it, _time(jan31, DateTime.utc(2024, 11, 30))),
        'Scaduto da 2 mesi',
      );
      expect(
        thresholdDistanceText(_en, _time(jan31, DateTime.utc(2024, 12, 31))),
        'Overdue by 31 days',
      );
    });
  });

  group('reminderEveryText', () {
    test('km only, time only, or both', () {
      expect(reminderEveryText(_it, _reminder(every: 15000)), 'Ogni 15.000 km');
      expect(
        reminderEveryText(
          _it,
          _reminder(
            interval: const ReminderInterval(
              value: 2,
              unit: IntervalUnit.years,
            ),
          ),
        ),
        'Ogni 2 anni',
      );
      final mixed = _reminder(
        every: 15000,
        interval: const ReminderInterval(value: 1, unit: IntervalUnit.years),
      );
      expect(reminderEveryText(_it, mixed), 'Ogni 15.000 km o 1 anno');
      expect(reminderEveryText(_en, mixed), 'Every 15,000 km or 1 year');
    });

    test('interval units are plural-aware', () {
      expect(
        reminderIntervalText(
          _it,
          const ReminderInterval(value: 1, unit: IntervalUnit.months),
        ),
        '1 mese',
      );
      expect(
        reminderIntervalText(
          _en,
          const ReminderInterval(value: 90, unit: IntervalUnit.days),
        ),
        '90 days',
      );
    });
  });

  group('urgentThreshold', () {
    test('the only threshold', () {
      final km = _km(1000);
      expect(urgentThreshold(ReminderProgress(km: km)), km);
    });

    test('the more advanced one; km on a tie', () {
      final km = _km(7500); // 50%
      final time = _time(jan31, DateTime.utc(2025, 2, 10)); // ~97%
      expect(urgentThreshold(ReminderProgress(km: km, time: time)), time);
      final sameKm = _km(15000, every: 30000);
      final half = TimeProgress(
        anchorDate: DateTime.utc(2025),
        dueDate: DateTime.utc(2025, 3, 2),
        today: toEpochDay(jan31),
      );
      expect(half.progress, 0.5);
      expect(urgentThreshold(ReminderProgress(km: sameKm, time: half)), sameKm);
    });

    test('an overdue threshold over a due-soon one; km when both are', () {
      final overdueKm = _km(15000);
      final dueToday = _time(jan31, jan31);
      expect(
        urgentThreshold(ReminderProgress(km: _km(14000), time: dueToday)),
        dueToday,
      );
      expect(
        urgentThreshold(ReminderProgress(km: overdueKm, time: dueToday)),
        overdueKm,
      );
    });
  });
}
