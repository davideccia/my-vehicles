import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/forms/form_validation.dart';
import 'package:my_vehicles/domain/forms/service_type_form.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';

void main() {
  const validator = ServiceTypeFormValidator();

  test('builds the service type with a trimmed label', () {
    const input = ServiceTypeFormInput(label: '  Tagliando ', icon: 'oil');
    expect(
      validator.validate(input),
      isA<ValidForm<ServiceTypeFormErrors, VehicleServiceType>>().having(
        (v) => v.value,
        'value',
        const VehicleServiceType(id: '', icon: 'oil', label: 'Tagliando'),
      ),
    );
  });

  test('prefills from an existing service type and keeps its id', () {
    const existing = VehicleServiceType(id: 't1', icon: 'tyre', label: 'Gomme');
    final input = ServiceTypeFormInput.fromServiceType(existing);
    expect(
      validator.validate(input),
      isA<ValidForm<ServiceTypeFormErrors, VehicleServiceType>>().having(
        (v) => v.value,
        'value',
        existing,
      ),
    );
  });

  test('a blank label is required and builds nothing', () {
    final validation = validator.validate(
      const ServiceTypeFormInput(label: '   ', icon: 'oil'),
    );
    expect(
      validation,
      isA<InvalidForm<ServiceTypeFormErrors, VehicleServiceType>>(),
    );
    expect(
      validation.errors,
      const ServiceTypeFormErrors(label: FieldError.required),
    );
  });

  group('iconKeysMatching', () {
    const keys = ['mdi-oil', 'mdi-car-wrench', 'mdi-tire'];

    test('returns every key for a blank query', () {
      expect(iconKeysMatching(keys, '  '), keys);
    });

    test('matches a trimmed query case-insensitively', () {
      expect(iconKeysMatching(keys, ' WRENCH '), ['mdi-car-wrench']);
      expect(iconKeysMatching(keys, 'zzz'), isEmpty);
    });
  });
}
