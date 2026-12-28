import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/forms/form_validation.dart';
import 'package:my_vehicles/domain/forms/vehicle_form.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_color_palette.dart';

void main() {
  // Current year 2026: valid years are 1886..2027.
  final validator = VehicleFormValidator(now: () => DateTime(2026, 6, 15));
  final valid = VehicleFormInput(
    plateNumber: 'AB123CD',
    brand: 'Fiat',
    model: 'Punto',
    year: '2015',
    fuelType: FuelType.diesel,
    purchaseOdometer: '12000',
    purchaseDate: DateTime.utc(2016, 3, 1),
    color: '#FF0000',
  );

  Vehicle built(VehicleFormInput input) => switch (validator.validate(input)) {
    ValidForm(:final value) => value,
    InvalidForm(:final errors) => fail('unexpected errors: $errors'),
  };

  VehicleFormErrors errorsOf(VehicleFormInput input) {
    final validation = validator.validate(input);
    expect(validation, isA<InvalidForm<VehicleFormErrors, Vehicle>>());
    return validation.errors;
  }

  test('builds the vehicle from valid input', () {
    expect(
      built(valid),
      Vehicle(
        id: '',
        plateNumber: 'AB123CD',
        brand: 'Fiat',
        model: 'Punto',
        year: 2015,
        fuelType: FuelType.diesel,
        fuelUnit: FuelUnit.liters,
        purchaseDate: DateTime.utc(2016, 3, 1),
        purchaseOdometer: 12000,
        color: '#FF0000',
      ),
    );
  });

  test(
    'a new form defaults to petrol, liters and the first palette colour',
    () {
      const input = VehicleFormInput();
      expect(input.fuelType, FuelType.petrol);
      expect(input.fuelUnit, FuelUnit.liters);
      expect(input.color, kVehicleColorPalette.first);
      expect(input.purchaseDate, isNull);
    },
  );

  test('prefills from an existing vehicle and keeps its id', () {
    final existing = Vehicle(
      id: 'v1',
      plateNumber: 'ZZ999ZZ',
      brand: 'Ford',
      model: 'Fiesta',
      year: 2010,
      fuelType: FuelType.petrol,
      fuelUnit: FuelUnit.liters,
      purchaseDate: DateTime.utc(2011),
      purchaseOdometer: 0,
      color: '#0000FF',
    );
    final input = VehicleFormInput.fromVehicle(existing);

    expect(input.year, '2010');
    expect(input.purchaseOdometer, '0');
    expect(built(input), existing);
  });

  test('prefills a missing purchase odometer as empty text', () {
    const existing = Vehicle(
      id: 'v1',
      plateNumber: 'ZZ999ZZ',
      brand: 'Ford',
      model: 'Fiesta',
      year: 2010,
      fuelType: FuelType.petrol,
      fuelUnit: FuelUnit.liters,
    );
    expect(VehicleFormInput.fromVehicle(existing).purchaseOdometer, '');
  });

  group('plate', () {
    test('typed text is uppercased', () {
      expect(normalizePlateInput('ab123cd'), 'AB123CD');
    });

    test('is saved uppercased and trimmed', () {
      expect(
        built(valid.copyWith(plateNumber: '  ab123cd ')).plateNumber,
        'AB123CD',
      );
    });
  });

  test('brand and model are saved trimmed', () {
    final vehicle = built(valid.copyWith(brand: ' Fiat ', model: ' Punto  '));
    expect(vehicle.brand, 'Fiat');
    expect(vehicle.model, 'Punto');
  });

  group('required fields', () {
    final cases = <String, (VehicleFormInput, VehicleFormErrors)>{
      'plate': (
        valid.copyWith(plateNumber: '  '),
        const VehicleFormErrors(plateNumber: FieldError.required),
      ),
      'brand': (
        valid.copyWith(brand: ''),
        const VehicleFormErrors(brand: FieldError.required),
      ),
      'model': (
        valid.copyWith(model: ' '),
        const VehicleFormErrors(model: FieldError.required),
      ),
      'year': (
        valid.copyWith(year: ''),
        const VehicleFormErrors(year: FieldError.invalidYear),
      ),
      'purchase odometer': (
        valid.copyWith(purchaseOdometer: ''),
        const VehicleFormErrors(purchaseOdometer: FieldError.required),
      ),
    };
    for (final MapEntry(key: field, value: (input, errors)) in cases.entries) {
      test('missing $field is an error and builds nothing', () {
        expect(errorsOf(input), errors);
      });
    }

    test('every missing field is reported at once', () {
      expect(
        errorsOf(const VehicleFormInput()),
        const VehicleFormErrors(
          plateNumber: FieldError.required,
          brand: FieldError.required,
          model: FieldError.required,
          year: FieldError.invalidYear,
          purchaseOdometer: FieldError.required,
        ),
      );
    });
  });

  test('purchase date is optional', () {
    expect(
      built(valid.copyWith(purchaseDate: () => null)).purchaseDate,
      isNull,
    );
  });

  test('year and purchase odometer must be digits only', () {
    expect(errorsOf(valid.copyWith(year: '20a5')).year, FieldError.invalidYear);
    expect(
      errorsOf(valid.copyWith(purchaseOdometer: '-1')).purchaseOdometer,
      FieldError.required,
    );
  });

  group('D4 deviation: year must be within 1886..current year + 1', () {
    test('accepts the bounds', () {
      expect(built(valid.copyWith(year: '1886')).year, 1886);
      expect(built(valid.copyWith(year: '2027')).year, 2027);
    });

    test('rejects years outside the range', () {
      for (final year in ['0', '1885', '2028', '99999']) {
        expect(
          errorsOf(valid.copyWith(year: year)).year,
          FieldError.invalidYear,
          reason: year,
        );
      }
    });

    test('follows the injected clock', () {
      final later = VehicleFormValidator(now: () => DateTime(2030));
      expect(
        later.validate(valid.copyWith(year: '2031')),
        isA<ValidForm<VehicleFormErrors, Vehicle>>(),
      );
    });
  });
}
