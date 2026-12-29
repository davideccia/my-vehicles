import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/forms/form_validation.dart';
import 'package:my_vehicles/domain/forms/reminder_form.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';

typedef _Valid = ValidForm<ReminderFormErrors, VehicleServiceReminder>;
typedef _Invalid = InvalidForm<ReminderFormErrors, Object>;

void main() {
  const validator = ReminderFormValidator();
  final today = DateTime.utc(2026, 12, 29);
  final kmOnly = ReminderFormInput(
    vehicleId: 'v1',
    vehicleServiceTypeId: 't1',
    every: '15000',
    createdAt: today,
  );

  VehicleServiceReminder? built(ReminderFormInput input) =>
      switch (validator.validate(input)) {
        ValidForm(:final value) => value,
        InvalidForm() => null,
      };

  test('a new input has no thresholds and counts time in months', () {
    final input = ReminderFormInput(createdAt: today);
    expect(input.every, '');
    expect(input.intervalValue, '');
    expect(input.intervalUnit, IntervalUnit.months);
  });

  test('builds a km-only reminder created on the given day', () {
    final validation = validator.validate(kmOnly);
    expect(validation.errors.hasErrors, isFalse);
    expect(
      built(kmOnly),
      VehicleServiceReminder(
        id: '',
        vehicleId: 'v1',
        vehicleServiceTypeId: 't1',
        every: 15000,
        createdAt: DateTime.utc(2026, 12, 29),
      ),
    );
  });

  test('builds a time-only reminder', () {
    final input = kmOnly.copyWith(
      every: '',
      intervalValue: '2',
      intervalUnit: IntervalUnit.years,
    );
    expect(
      built(input),
      VehicleServiceReminder(
        id: '',
        vehicleId: 'v1',
        vehicleServiceTypeId: 't1',
        interval: const ReminderInterval(value: 2, unit: IntervalUnit.years),
        createdAt: DateTime.utc(2026, 12, 29),
      ),
    );
  });

  test('builds a reminder with both thresholds', () {
    final input = kmOnly.copyWith(intervalValue: '12');
    final reminder = built(input)!;
    expect(reminder.every, 15000);
    expect(
      reminder.interval,
      const ReminderInterval(value: 12, unit: IntervalUnit.months),
    );
  });

  test('the creation day is stored without its time of day', () {
    final input = ReminderFormInput(
      vehicleId: 'v1',
      vehicleServiceTypeId: 't1',
      every: '1',
      createdAt: DateTime.utc(2026, 12, 29, 18, 30),
    );
    expect(built(input)!.createdAt, DateTime.utc(2026, 12, 29));
  });

  group('editing', () {
    final existing = VehicleServiceReminder(
      id: 'r1',
      vehicleId: 'v1',
      vehicleServiceTypeId: 't1',
      every: 10000,
      interval: const ReminderInterval(value: 90, unit: IntervalUnit.days),
      createdAt: DateTime.utc(2025, 5, 4),
    );

    test('fromReminder prefills every field', () {
      final input = ReminderFormInput.fromReminder(existing);
      expect(input.id, 'r1');
      expect(input.every, '10000');
      expect(input.intervalValue, '90');
      expect(input.intervalUnit, IntervalUnit.days);
      expect(input.createdAt, DateTime.utc(2025, 5, 4));
    });

    test('round-trips through the validator', () {
      expect(built(ReminderFormInput.fromReminder(existing)), existing);
      final kmReminder = existing.copyWith(interval: null);
      expect(built(ReminderFormInput.fromReminder(kmReminder)), kmReminder);
      final timeReminder = existing.copyWith(every: null);
      expect(built(ReminderFormInput.fromReminder(timeReminder)), timeReminder);
    });

    test('keeps the creation day when the thresholds change', () {
      final input = ReminderFormInput.fromReminder(existing)
          .copyWith(every: '', intervalValue: '6');
      expect(built(input)!.createdAt, DateTime.utc(2025, 5, 4));
      expect(built(input)!.every, isNull);
    });

    test('a time-less reminder edits in months by default', () {
      final input = ReminderFormInput.fromReminder(
        existing.copyWith(interval: null),
      );
      expect(input.intervalValue, '');
      expect(input.intervalUnit, IntervalUnit.months);
    });
  });

  group('required fields', () {
    final cases = <String, (ReminderFormInput, ReminderFormErrors)>{
      'vehicle': (
        kmOnly.copyWith(vehicleId: ''),
        const ReminderFormErrors(vehicleId: FieldError.required),
      ),
      'service type': (
        kmOnly.copyWith(vehicleServiceTypeId: ''),
        const ReminderFormErrors(vehicleServiceTypeId: FieldError.required),
      ),
      'threshold': (
        kmOnly.copyWith(every: '', intervalValue: ''),
        const ReminderFormErrors(noThreshold: true),
      ),
    };
    for (final MapEntry(key: field, value: (input, errors)) in cases.entries) {
      test('missing $field is an error and builds nothing', () {
        final validation = validator.validate(input);
        expect(validation, isA<_Invalid>());
        expect(validation.errors, errors);
      });
    }

    test('blank thresholds count as missing', () {
      final input = kmOnly.copyWith(every: '  ', intervalValue: ' ');
      expect(
        validator.validate(input).errors,
        const ReminderFormErrors(noThreshold: true),
      );
    });
  });

  group('every', () {
    test('must be an integer greater than zero', () {
      expect(
        validator.validate(kmOnly.copyWith(every: '0')).errors,
        const ReminderFormErrors(every: FieldError.notPositive),
      );
      for (final every in ['-1', 'abc', '1.5']) {
        final validation = validator.validate(kmOnly.copyWith(every: every));
        expect(validation, isA<_Invalid>(), reason: every);
        expect(validation.errors.every, FieldError.required, reason: every);
      }
    });

    test('of 1 is accepted', () {
      expect(validator.validate(kmOnly.copyWith(every: '1')), isA<_Valid>());
    });

    test('is checked even when the time interval is valid', () {
      final input = kmOnly.copyWith(every: '0', intervalValue: '6');
      expect(
        validator.validate(input).errors,
        const ReminderFormErrors(every: FieldError.notPositive),
      );
    });
  });

  group('interval value', () {
    ReminderFormInput time(String value, IntervalUnit unit) =>
        kmOnly.copyWith(every: '', intervalValue: value, intervalUnit: unit);

    test('must be an integer greater than zero', () {
      expect(
        validator.validate(time('0', IntervalUnit.days)).errors,
        const ReminderFormErrors(intervalValue: FieldError.notPositive),
      );
      expect(
        validator.validate(time('x', IntervalUnit.days)).errors,
        const ReminderFormErrors(intervalValue: FieldError.required),
      );
    });

    test('is capped at ten years in every unit', () {
      for (final (max, unit) in [
        ('3650', IntervalUnit.days),
        ('120', IntervalUnit.months),
        ('10', IntervalUnit.years),
      ]) {
        expect(validator.validate(time(max, unit)), isA<_Valid>());
      }
      for (final (over, unit) in [
        ('3651', IntervalUnit.days),
        ('121', IntervalUnit.months),
        ('11', IntervalUnit.years),
      ]) {
        expect(
          validator.validate(time(over, unit)).errors,
          const ReminderFormErrors(intervalValue: FieldError.tooLarge),
          reason: '$over ${unit.name}',
        );
      }
    });

    test('is checked again when the unit changes', () {
      final input = time('36', IntervalUnit.months);
      expect(validator.validate(input), isA<_Valid>());
      expect(
        validator
            .validate(input.copyWith(intervalUnit: IntervalUnit.years))
            .errors
            .intervalValue,
        FieldError.tooLarge,
      );
    });
  });
}
