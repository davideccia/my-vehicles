import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/forms/form_validation.dart';
import 'package:my_vehicles/domain/forms/service_form.dart';
import 'package:my_vehicles/domain/models/vehicle_service.dart';

void main() {
  const validator = ServiceFormValidator();
  final date = DateTime.utc(2024, 2, 10);
  final valid = ServiceFormInput(
    vehicleId: 'v1',
    vehicleServiceTypeId: 't1',
    date: date,
    amount: '120,5',
    odometer: '50000',
  );

  VehicleService built(ServiceFormInput input) =>
      switch (validator.validate(input)) {
        ValidForm(:final value) => value,
        InvalidForm(:final errors) => fail('unexpected errors: $errors'),
      };

  ServiceFormErrors errorsOf(ServiceFormInput input) {
    final validation = validator.validate(input);
    expect(validation, isA<InvalidForm<ServiceFormErrors, VehicleService>>());
    return validation.errors;
  }

  test('builds the service from valid input', () {
    expect(
      built(valid),
      VehicleService(
        id: '',
        vehicleId: 'v1',
        vehicleServiceTypeId: 't1',
        date: date,
        amount: 120.5,
        odometer: 50000,
      ),
    );
  });

  test('prefills from an existing service and keeps its id', () {
    final existing = VehicleService(
      id: 's1',
      vehicleId: 'v1',
      vehicleServiceTypeId: 't1',
      date: date,
      amount: 99.9,
      place: 'Garage',
      notes: 'Oil',
      odometer: 1000,
    );
    final input = ServiceFormInput.fromService(existing);

    expect(input.amount, '99.90');
    expect(input.odometer, '1000');
    expect(built(input), existing);
  });

  test('place and notes are saved trimmed, blank becomes null', () {
    final service = built(valid.copyWith(place: ' Garage ', notes: ' Oil '));
    expect(service.place, 'Garage');
    expect(service.notes, 'Oil');

    final blank = built(valid.copyWith(place: '  ', notes: ''));
    expect(blank.place, isNull);
    expect(blank.notes, isNull);
  });

  group('required fields', () {
    final cases = <String, (ServiceFormInput, ServiceFormErrors)>{
      'vehicle': (
        valid.copyWith(vehicleId: ''),
        const ServiceFormErrors(vehicleId: FieldError.required),
      ),
      'service type': (
        valid.copyWith(vehicleServiceTypeId: ''),
        const ServiceFormErrors(vehicleServiceTypeId: FieldError.required),
      ),
      'amount': (
        valid.copyWith(amount: ''),
        const ServiceFormErrors(amount: FieldError.required),
      ),
      'odometer': (
        valid.copyWith(odometer: ''),
        const ServiceFormErrors(odometer: FieldError.required),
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
      errorsOf(valid.copyWith(odometer: '5O000')).odometer,
      FieldError.required,
    );
  });

  test('D4 deviation: service amount must be > 0', () {
    for (final amount in ['0', '-10', '0,00']) {
      expect(
        errorsOf(valid.copyWith(amount: amount)).amount,
        FieldError.notPositive,
        reason: amount,
      );
    }
  });
}
