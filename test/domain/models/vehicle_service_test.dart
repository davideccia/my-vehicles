import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/vehicle_service.dart';

void main() {
  VehicleService service() => VehicleService(
    id: 's1',
    vehicleId: 'v1',
    vehicleServiceTypeId: 'st1',
    date: DateTime.utc(2024, 3, 10),
    amount: 89.50,
    odometer: 20000,
  );

  group('VehicleService', () {
    test('has value equality', () {
      expect(service(), service());
      expect(service().hashCode, service().hashCode);
      expect(service(), isNot(service().copyWith(amount: 120.0)));
    });

    test('copyWith replaces and keeps fields', () {
      final edited = service().copyWith(
        amount: 120.0,
        place: () => 'Officina Roma',
      );
      expect(edited.amount, 120.0);
      expect(edited.place, 'Officina Roma');
      expect(edited.vehicleServiceTypeId, 'st1');
      expect(service().copyWith(), service());
    });

    test('copyWith clears nullable fields', () {
      final cleared = service()
          .copyWith(notes: () => 'oil')
          .copyWith(notes: () => null, odometer: () => null);
      expect(cleared.notes, isNull);
      expect(cleared.odometer, isNull);
    });
  });
}
