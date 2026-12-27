import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/service_type_last_service.dart';
import 'package:my_vehicles/domain/models/vehicle_count.dart';
import 'package:my_vehicles/domain/models/vehicle_max_odometer.dart';

void main() {
  test('VehicleCount has value equality', () {
    expect(
      const VehicleCount(vehicleId: 'v1', count: 2),
      const VehicleCount(vehicleId: 'v1', count: 2),
    );
    expect(
      const VehicleCount(vehicleId: 'v1', count: 2),
      isNot(const VehicleCount(vehicleId: 'v1', count: 3)),
    );
  });

  test('VehicleMaxOdometer has value equality', () {
    expect(
      const VehicleMaxOdometer(vehicleId: 'v1', maxOdometer: 15000),
      const VehicleMaxOdometer(vehicleId: 'v1', maxOdometer: 15000),
    );
    expect(
      const VehicleMaxOdometer(vehicleId: 'v1', maxOdometer: 15000),
      isNot(const VehicleMaxOdometer(vehicleId: 'v2', maxOdometer: 15000)),
    );
  });

  test('ServiceTypeLastService has value equality', () {
    ServiceTypeLastService last({double? amount}) => ServiceTypeLastService(
      vehicleId: 'v1',
      vehicleServiceTypeId: 'st1',
      lastOdometer: 50000,
      lastDate: DateTime.utc(2024, 3, 10),
      lastAmount: amount,
    );
    expect(last(amount: 150.0), last(amount: 150.0));
    expect(last(amount: 150.0).hashCode, last(amount: 150.0).hashCode);
    expect(last(amount: 150.0), isNot(last()));
  });
}
