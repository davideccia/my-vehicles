import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';

void main() {
  final reminder = VehicleServiceReminder(
    id: 'rem1',
    vehicleId: 'v1',
    vehicleServiceTypeId: 'st1',
    every: 10000,
    interval: const ReminderInterval(value: 1, unit: IntervalUnit.years),
    createdAt: DateTime.utc(2026, 3, 1),
  );

  group('VehicleServiceReminder', () {
    test('has value equality', () {
      expect(reminder, reminder.copyWith());
      expect(reminder.hashCode, reminder.copyWith().hashCode);
      expect(reminder, isNot(reminder.copyWith(every: 15000)));
      expect(
        reminder,
        isNot(
          reminder.copyWith(
            interval: const ReminderInterval(
              value: 1,
              unit: IntervalUnit.months,
            ),
          ),
        ),
      );
      expect(
        reminder,
        isNot(reminder.copyWith(createdAt: DateTime.utc(2026, 3, 2))),
      );
    });

    test('copyWith replaces fields', () {
      final edited = reminder.copyWith(every: 15000);
      expect(edited.every, 15000);
      expect(edited.vehicleId, 'v1');
      expect(edited.interval, reminder.interval);
    });

    test('copyWith clears every or interval when given null', () {
      expect(reminder.copyWith(every: null).every, isNull);
      expect(reminder.copyWith(interval: null).interval, isNull);
      expect(reminder.copyWith(every: null).interval, reminder.interval);
    });
  });

  group('IntervalUnit', () {
    test('round-trips its wire name', () {
      for (final unit in IntervalUnit.values) {
        expect(IntervalUnit.fromWireName(unit.wireName), unit);
      }
      expect(IntervalUnit.months.wireName, 'MONTHS');
      expect(() => IntervalUnit.fromWireName('WEEKS'), throwsArgumentError);
    });

    test('caps every unit at ten years', () {
      expect(IntervalUnit.days.maxValue, 3650);
      expect(IntervalUnit.months.maxValue, 120);
      expect(IntervalUnit.years.maxValue, 10);
    });
  });
}
