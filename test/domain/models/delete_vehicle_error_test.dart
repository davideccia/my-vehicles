import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/delete_vehicle_error.dart';
import 'package:my_vehicles/utils/result.dart';

String describe(DeleteVehicleError error) => switch (error) {
  VehicleHasRefuelsError() => 'refuels',
  VehicleHasServicesError() => 'services',
  VehicleHasServiceRemindersError() => 'reminders',
};

void main() {
  test('every case is matched by an exhaustive switch', () {
    expect(describe(const VehicleHasRefuelsError()), 'refuels');
    expect(describe(const VehicleHasServicesError()), 'services');
    expect(describe(const VehicleHasServiceRemindersError()), 'reminders');
  });

  test('is an Exception that fits Result.error', () {
    const Result<void> result = Result.error(VehicleHasRefuelsError());
    expect(result, isA<Error<void>>());
    expect((result as Error<void>).error, isA<DeleteVehicleError>());
  });
}
