import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/forms/form_validation.dart';
import 'package:my_vehicles/domain/forms/reminder_form.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';

void main() {
  const validator = ReminderFormValidator();
  const valid = ReminderFormInput(
    vehicleId: 'v1',
    vehicleServiceTypeId: 't1',
    every: '15000',
  );

  test('builds the reminder from valid input', () {
    final validation = validator.validate(valid);

    expect(
      validation,
      isA<ValidForm<ReminderFormErrors, VehicleServiceReminder>>().having(
        (v) => v.value,
        'value',
        const VehicleServiceReminder(
          id: '',
          vehicleId: 'v1',
          vehicleServiceTypeId: 't1',
          every: 15000,
        ),
      ),
    );
    expect(validation.errors.hasErrors, isFalse);
  });

  test('keeps the id of the edited reminder', () {
    const existing = VehicleServiceReminder(
      id: 'r1',
      vehicleId: 'v1',
      vehicleServiceTypeId: 't1',
      every: 10000,
    );
    final input = ReminderFormInput.fromReminder(existing);

    expect(input.every, '10000');
    expect(
      validator.validate(input),
      isA<ValidForm<ReminderFormErrors, VehicleServiceReminder>>().having(
        (v) => v.value,
        'value',
        existing,
      ),
    );
  });

  group('required fields', () {
    final cases = <String, (ReminderFormInput, ReminderFormErrors)>{
      'vehicle': (
        valid.copyWith(vehicleId: ''),
        const ReminderFormErrors(vehicleId: FieldError.required),
      ),
      'service type': (
        valid.copyWith(vehicleServiceTypeId: ''),
        const ReminderFormErrors(vehicleServiceTypeId: FieldError.required),
      ),
      'every': (
        valid.copyWith(every: ''),
        const ReminderFormErrors(every: FieldError.required),
      ),
    };
    for (final MapEntry(key: field, value: (input, errors)) in cases.entries) {
      test('missing $field is an error and builds nothing', () {
        final validation = validator.validate(input);
        expect(validation, isA<InvalidForm<ReminderFormErrors, Object>>());
        expect(validation.errors, errors);
      });
    }
  });

  test('every must be an integer greater than zero', () {
    for (final every in ['0', '-1', 'abc', '1.5']) {
      final validation = validator.validate(valid.copyWith(every: every));
      expect(validation, isA<InvalidForm<ReminderFormErrors, Object>>());
      expect(validation.errors.every, FieldError.required, reason: every);
    }
  });

  test('every of 1 is accepted', () {
    expect(
      validator.validate(valid.copyWith(every: '1')),
      isA<ValidForm<ReminderFormErrors, VehicleServiceReminder>>(),
    );
  });
}
