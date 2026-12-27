import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/vehicle_refuel.dart';

void main() {
  VehicleRefuel refuel() => VehicleRefuel(
    id: 'r1',
    vehicleId: 'v1',
    date: DateTime.utc(2024, 1, 15),
    unitPrice: 1.85,
    liters: 40.0,
    totalPrice: 74.0,
    tankStatus: 100,
    place: 'Roma',
    odometer: 10000,
  );

  group('VehicleRefuel', () {
    test('has value equality', () {
      expect(refuel(), refuel());
      expect(refuel().hashCode, refuel().hashCode);
      expect(refuel(), isNot(refuel().copyWith(liters: 55.0)));
    });

    test('copyWith replaces and keeps fields', () {
      final edited = refuel().copyWith(liters: 55.0, totalPrice: 101.75);
      expect(edited.liters, 55.0);
      expect(edited.totalPrice, 101.75);
      expect(edited.copyWith(liters: 40.0, totalPrice: 74.0), refuel());
    });

    test('copyWith sets and clears nullable fields', () {
      final cleared = refuel().copyWith(
        tankStatus: () => null,
        place: () => null,
        odometer: () => null,
      );
      expect(cleared.tankStatus, isNull);
      expect(cleared.place, isNull);
      expect(cleared.odometer, isNull);
      expect(cleared.copyWith(odometer: () => 12000).odometer, 12000);
    });
  });
}
