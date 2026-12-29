import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';

void main() {
  group('FuelType', () {
    test('wire names are the stored names, which must not change', () {
      expect(FuelType.values.map((e) => e.wireName), ['PETROL', 'DIESEL']);
    });

    test('fromWireName round-trips every value', () {
      for (final type in FuelType.values) {
        expect(FuelType.fromWireName(type.wireName), type);
      }
    });

    test('fromWireName rejects unknown values', () {
      expect(() => FuelType.fromWireName('petrol'), throwsArgumentError);
      expect(() => FuelType.fromWireName('LPG'), throwsArgumentError);
    });
  });

  group('FuelUnit', () {
    test('wire name and physical unit', () {
      expect(FuelUnit.values.map((e) => e.wireName), ['LITERS']);
      expect(FuelUnit.liters.physicalUnit, 'L');
    });

    test('fromWireName round-trips and rejects unknown values', () {
      expect(FuelUnit.fromWireName('LITERS'), FuelUnit.liters);
      expect(() => FuelUnit.fromWireName('GALLONS'), throwsArgumentError);
    });
  });
}
