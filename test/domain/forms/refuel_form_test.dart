import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/forms/form_validation.dart';
import 'package:my_vehicles/domain/forms/refuel_form.dart';
import 'package:my_vehicles/domain/models/vehicle_refuel.dart';

void main() {
  const validator = RefuelFormValidator();
  final date = DateTime.utc(2024, 1, 15);
  final valid = RefuelFormInput(
    vehicleId: 'v1',
    date: date,
    unitPrice: '1,85',
    totalPrice: '74',
    liters: '40.00',
    odometer: '120000',
  );

  VehicleRefuel built(RefuelFormInput input) =>
      switch (validator.validate(input)) {
        ValidForm(:final value) => value,
        InvalidForm(:final errors) => fail('unexpected errors: $errors'),
      };

  RefuelFormErrors errorsOf(RefuelFormInput input) {
    final validation = validator.validate(input);
    expect(validation, isA<InvalidForm<RefuelFormErrors, VehicleRefuel>>());
    return validation.errors;
  }

  test('builds the refuel from valid input', () {
    expect(
      built(valid),
      VehicleRefuel(
        id: '',
        vehicleId: 'v1',
        date: date,
        unitPrice: 1.85,
        liters: 40,
        totalPrice: 74,
        odometer: 120000,
      ),
    );
  });

  test('prefills from an existing refuel and keeps its id', () {
    final existing = VehicleRefuel(
      id: 'r1',
      vehicleId: 'v1',
      date: date,
      unitPrice: 1.859,
      liters: 40.5,
      totalPrice: 75.29,
      tankStatus: 75,
      place: 'Eni',
      odometer: 1000,
    );
    final input = RefuelFormInput.fromRefuel(existing);

    expect(input.unitPrice, '1.859');
    expect(input.liters, '40.50');
    expect(input.totalPrice, '75.29');
    expect(input.odometer, '1000');
    expect(input.tankStatusEnabled, isTrue);
    expect(input.userEditedLiters, isFalse);
    expect(built(input), existing);
  });

  test('a refuel without tank status prefills the toggle off at 50', () {
    final input = RefuelFormInput.fromRefuel(
      VehicleRefuel(
        id: 'r1',
        vehicleId: 'v1',
        date: date,
        unitPrice: 1,
        liters: 1,
        totalPrice: 1,
      ),
    );
    expect(input.tankStatusEnabled, isFalse);
    expect(input.tankStatus, 50);
    expect(input.odometer, '');
  });

  group('tank status', () {
    test('is saved truncated when enabled', () {
      final input = valid.copyWith(tankStatusEnabled: true, tankStatus: 62.9);
      expect(built(input).tankStatus, 62);
    });

    test('is null when disabled', () {
      expect(built(valid.copyWith(tankStatus: 80)).tankStatus, isNull);
    });
  });

  test('place is saved trimmed and blank place becomes null', () {
    expect(built(valid.copyWith(place: '  Eni ')).place, 'Eni');
    expect(built(valid.copyWith(place: '   ')).place, isNull);
  });

  group('required fields', () {
    final cases = <String, (RefuelFormInput, RefuelFormErrors)>{
      'vehicle': (
        valid.copyWith(vehicleId: ''),
        const RefuelFormErrors(vehicleId: FieldError.required),
      ),
      'unit price': (
        valid.withUnitPrice('').withLiters('40'),
        const RefuelFormErrors(unitPrice: FieldError.required),
      ),
      'total price': (
        valid.withTotalPrice('abc'),
        const RefuelFormErrors(totalPrice: FieldError.required),
      ),
      'liters': (
        valid.withLiters(''),
        const RefuelFormErrors(liters: FieldError.required),
      ),
      'odometer': (
        valid.copyWith(odometer: ''),
        const RefuelFormErrors(odometer: FieldError.required),
      ),
    };
    for (final MapEntry(key: field, value: (input, errors)) in cases.entries) {
      test('missing $field is an error and builds nothing', () {
        expect(errorsOf(input), errors);
      });
    }
  });

  test('odometer must be digits only', () {
    expect(
      errorsOf(valid.copyWith(odometer: '12.5')).odometer,
      FieldError.required,
    );
  });

  test('D4 deviation: unit price, total price and liters must be > 0', () {
    final input = RefuelFormInput(
      vehicleId: 'v1',
      date: date,
      odometer: '1',
    ).withUnitPrice('0').withTotalPrice('-74').withLiters('0,00');

    expect(
      errorsOf(input),
      const RefuelFormErrors(
        unitPrice: FieldError.notPositive,
        totalPrice: FieldError.notPositive,
        liters: FieldError.notPositive,
      ),
    );
  });

  group('auto-liters', () {
    final blank = RefuelFormInput(vehicleId: 'v1', date: date);

    test('derives liters from unit price and total, rounded up', () {
      final input = blank.withUnitPrice('1.999').withTotalPrice('50');
      expect(input.liters, '25.02');
    });

    test('accepts a comma decimal separator', () {
      final input = blank.withUnitPrice('1,85').withTotalPrice('74');
      expect(input.liters, '40.00');
    });

    test('recomputes on every price change', () {
      final input = blank
          .withTotalPrice('74')
          .withUnitPrice('1.85')
          .withTotalPrice('37');
      expect(input.liters, '20.00');
    });

    test('leaves liters unchanged while a price is missing or zero', () {
      final input = blank.withUnitPrice('1.85').withTotalPrice('74');
      expect(input.withUnitPrice('').liters, '40.00');
      expect(input.withUnitPrice('0').liters, '40.00');
      expect(input.withTotalPrice('x').liters, '40.00');
    });

    test('stops once the user edits liters, even if cleared', () {
      final input = blank
          .withUnitPrice('1.85')
          .withTotalPrice('74')
          .withLiters('')
          .withTotalPrice('100');
      expect(input.userEditedLiters, isTrue);
      expect(input.liters, '');
    });

    test('also runs in edit mode until liters are edited', () {
      final input = RefuelFormInput.fromRefuel(
        VehicleRefuel(
          id: 'r1',
          vehicleId: 'v1',
          date: date,
          unitPrice: 2,
          liters: 10,
          totalPrice: 20,
        ),
      ).withTotalPrice('30');
      expect(input.liters, '15.00');
    });
  });
}
