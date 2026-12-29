import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/forms/form_validation.dart';
import 'package:my_vehicles/domain/forms/reminder_form.dart';

void main() {
  group('digitsOnly', () {
    test('drops every non-digit character', () {
      expect(digitsOnly('12a.3 4-'), '1234');
      expect(digitsOnly('abc'), '');
    });
  });

  group('parseDigits', () {
    test('parses digit-only text', () {
      expect(parseDigits('0'), 0);
      expect(parseDigits('123456'), 123456);
    });

    test('rejects empty text, signs, separators and spaces', () {
      for (final text in ['', '-5', '+5', '1.5', '1,5', ' 12', '12 ', 'abc']) {
        expect(parseDigits(text), isNull, reason: text);
      }
    });
  });

  group('trimToNull', () {
    test('trims text and turns blank text into null', () {
      expect(trimToNull('  Eni  '), 'Eni');
      expect(trimToNull(''), isNull);
      expect(trimToNull('   '), isNull);
    });
  });

  group('submitAttempted gating', () {
    const validator = ReminderFormValidator();
    final blank = ReminderFormInput(createdAt: DateTime.utc(2026, 12, 29));

    test('hides errors before the first submit', () {
      expect(
        validator.visibleErrors(blank, submitAttempted: false),
        const ReminderFormErrors(),
      );
    });

    test('shows errors once submit was attempted', () {
      expect(
        validator.visibleErrors(blank, submitAttempted: true),
        const ReminderFormErrors(
          vehicleId: FieldError.required,
          vehicleServiceTypeId: FieldError.required,
          noThreshold: true,
        ),
      );
    });

    test('shows no errors after submit when the input is valid', () {
      final input = ReminderFormInput(
        vehicleId: 'v1',
        vehicleServiceTypeId: 't1',
        every: '15000',
        createdAt: DateTime.utc(2026, 12, 29),
      );
      expect(
        validator.visibleErrors(input, submitAttempted: true).hasErrors,
        isFalse,
      );
    });
  });
}
