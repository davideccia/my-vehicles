import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';

void main() {
  Vehicle vehicle() => Vehicle(
    id: 'v1',
    plateNumber: 'AA000AA',
    brand: 'Fiat',
    model: '500',
    year: 2020,
    fuelType: FuelType.petrol,
    fuelUnit: FuelUnit.liters,
    purchaseDate: DateTime.utc(2020, 6, 1),
    purchaseOdometer: 0,
  );

  group('Vehicle', () {
    test('defaults color to #4CAF50', () {
      expect(vehicle().color, '#4CAF50');
      expect(Vehicle.defaultColor, '#4CAF50');
    });

    test('has value equality', () {
      expect(vehicle(), vehicle());
      expect(vehicle().hashCode, vehicle().hashCode);
      expect(vehicle(), isNot(vehicle().copyWith(brand: 'Alfa Romeo')));
    });

    test('copyWith with no arguments returns an equal copy', () {
      expect(vehicle().copyWith(), vehicle());
    });

    test('copyWith replaces fields', () {
      final edited = vehicle().copyWith(
        brand: 'Alfa Romeo',
        model: 'Giulia',
        fuelType: FuelType.diesel,
        color: '#FF0000',
      );
      expect(edited.brand, 'Alfa Romeo');
      expect(edited.model, 'Giulia');
      expect(edited.fuelType, FuelType.diesel);
      expect(edited.color, '#FF0000');
      expect(edited.plateNumber, 'AA000AA');
    });

    test('copyWith clears nullable fields', () {
      final cleared = vehicle().copyWith(
        purchaseDate: () => null,
        purchaseOdometer: () => null,
      );
      expect(cleared.purchaseDate, isNull);
      expect(cleared.purchaseOdometer, isNull);
    });

    test('toString names the fields', () {
      expect(vehicle().toString(), contains('plateNumber: AA000AA'));
    });
  });
}
