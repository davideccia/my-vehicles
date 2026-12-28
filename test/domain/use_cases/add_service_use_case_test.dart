// Port of the Kotlin VehicleServiceViewModelOdometerTest (Step 2.26).
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_repository.dart';
import 'package:my_vehicles/domain/models/save_record_error.dart';
import 'package:my_vehicles/domain/use_cases/add_service_use_case.dart';
import 'package:my_vehicles/utils/result.dart';

import '../../data/repositories/result_helpers.dart';
import 'odometer_fixtures.dart';

class _MockServiceRepository extends Mock implements VehicleServiceRepository {}

void main() {
  late OdometerFixture f;
  late AddServiceUseCase addService;

  setUp(() {
    f = OdometerFixture();
    addService = AddServiceUseCase(
      vehicleRepository: f.vehicles,
      refuelRepository: f.refuels,
      serviceRepository: f.services,
    );
  });

  tearDown(() => f.db.close());

  test('addService_blocksWhenOdometerBelowMax', () async {
    okValue(await f.services.add(testService(odometer: 15000)));

    final result = await addService(testService(odometer: 10000));

    expect(errorOf(result), const OdometerTooLowError(15000));
    expect(await f.allServices(), hasLength(1));
  });

  test('addService_savesWhenOdometerEqualToMax', () async {
    okValue(await f.services.add(testService(odometer: 15000)));

    okValue(await addService(testService(odometer: 15000)));

    expect(await f.allServices(), hasLength(2));
  });

  test('addService_savesWhenOdometerAboveMax', () async {
    okValue(await f.services.add(testService(odometer: 15000)));

    okValue(await addService(testService(odometer: 20000)));

    expect(await f.allServices(), hasLength(2));
  });

  test('addService_considersVehiclePurchaseOdometer', () async {
    final vehicle = okValue(
      await f.vehicles.add(testVehicle(purchaseOdometer: 50000)),
    );

    final result = await addService(
      testService(vehicleId: vehicle.id, odometer: 30000),
    );

    expect(errorOf(result), const OdometerTooLowError(50000));
    expect(await f.allServices(), isEmpty);
  });

  test('addService_considersRefuelOdometer', () async {
    okValue(await f.refuels.add(testRefuel(odometer: 25000)));

    final result = await addService(testService(odometer: 10000));

    expect(errorOf(result), const OdometerTooLowError(25000));
    expect(await f.allServices(), isEmpty);
  });

  test('addService_savesFirstRecordWithNoMax', () async {
    final saved = okValue(await addService(testService(odometer: 5000)));

    expect(await f.allServices(), [saved]);
  });

  test('a null odometer skips the check', () async {
    okValue(await f.services.add(testService(odometer: 15000)));

    okValue(await addService(testService(odometer: null)));

    expect(await f.allServices(), hasLength(2));
  });

  test('repository failures pass through unchanged', () async {
    final failure = Exception('db closed');
    final services = _MockServiceRepository();
    when(() => services.getMaxOdometerForVehicle(any()))
        .thenAnswer((_) async => Result.error(failure));
    final useCase = AddServiceUseCase(
      vehicleRepository: f.vehicles,
      refuelRepository: f.refuels,
      serviceRepository: services,
    );

    expect(errorOf(await useCase(testService())), same(failure));
    verifyNever(() => services.add(testService()));
  });
}
