import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';

void main() {
  const reminder = VehicleServiceReminder(
    id: 'rem1',
    vehicleId: 'v1',
    vehicleServiceTypeId: 'st1',
    every: 10000,
  );

  group('VehicleServiceReminder', () {
    test('has value equality', () {
      expect(reminder, reminder.copyWith());
      expect(reminder.hashCode, reminder.copyWith().hashCode);
      expect(reminder, isNot(reminder.copyWith(every: 15000)));
    });

    test('copyWith replaces fields', () {
      final edited = reminder.copyWith(every: 15000);
      expect(edited.every, 15000);
      expect(edited.vehicleId, 'v1');
    });
  });
}
