// Port of the Kotlin VehicleRefuelViewModelOdometerTest (Step 2.25).
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_vehicles/data/repositories/vehicle_refuel_repository.dart';
import 'package:my_vehicles/domain/models/save_record_error.dart';
import 'package:my_vehicles/domain/use_cases/add_refuel_use_case.dart';
import 'package:my_vehicles/utils/result.dart';

import '../../data/repositories/result_helpers.dart';
import 'odometer_fixtures.dart';

class _MockRefuelRepository extends Mock implements VehicleRefuelRepository {}

void main() {
  late OdometerFixture f;
  late AddRefuelUseCase addRefuel;

  setUp(() {
    f = OdometerFixture();
    addRefuel = AddRefuelUseCase(
      vehicleRepository: f.vehicles,
      refuelRepository: f.refuels,
      serviceRepository: f.services,
    );
  });

  tearDown(() => f.db.close());

  test('addRefuel_blocksWhenOdometerBelowMax', () async {
    okValue(await f.refuels.add(testRefuel(odometer: 15000)));

    final result = await addRefuel(testRefuel(odometer: 10000));

    expect(errorOf(result), const OdometerTooLowError(15000));
    expect(await f.allRefuels(), hasLength(1));
  });

  test('addRefuel_savesWhenOdometerEqualToMax', () async {
    okValue(await f.refuels.add(testRefuel(odometer: 15000)));

    okValue(await addRefuel(testRefuel(odometer: 15000)));

    expect(await f.allRefuels(), hasLength(2));
  });

  test('addRefuel_savesWhenOdometerAboveMax', () async {
    okValue(await f.refuels.add(testRefuel(odometer: 15000)));

    okValue(await addRefuel(testRefuel(odometer: 20000)));

    expect(await f.allRefuels(), hasLength(2));
  });

  test('addRefuel_considersVehiclePurchaseOdometer', () async {
    final vehicle = okValue(
      await f.vehicles.add(testVehicle(purchaseOdometer: 50000)),
    );

    final result = await addRefuel(
      testRefuel(vehicleId: vehicle.id, odometer: 30000),
    );

    expect(errorOf(result), const OdometerTooLowError(50000));
    expect(await f.allRefuels(), isEmpty);
  });

  test('addRefuel_considersServiceOdometer', () async {
    okValue(await f.services.add(testService(odometer: 25000)));

    final result = await addRefuel(testRefuel(odometer: 10000));

    expect(errorOf(result), const OdometerTooLowError(25000));
    expect(await f.allRefuels(), isEmpty);
  });

  test('addRefuel_savesFirstRecordWithNoMax', () async {
    final saved = okValue(await addRefuel(testRefuel(odometer: 5000)));

    expect(await f.allRefuels(), [saved]);
  });

  test('only records of the same vehicle count', () async {
    okValue(await f.refuels.add(testRefuel(vehicleId: 'v2', odometer: 90000)));

    okValue(await addRefuel(testRefuel(odometer: 5000)));
  });

  test('a null odometer skips the check', () async {
    okValue(await f.refuels.add(testRefuel(odometer: 15000)));

    okValue(await addRefuel(testRefuel(odometer: null)));

    expect(await f.allRefuels(), hasLength(2));
  });

  test('repository failures pass through unchanged', () async {
    final failure = Exception('db closed');
    final refuels = _MockRefuelRepository();
    when(() => refuels.getMaxOdometerForVehicle(any()))
        .thenAnswer((_) async => Result.error(failure));
    final useCase = AddRefuelUseCase(
      vehicleRepository: f.vehicles,
      refuelRepository: refuels,
      serviceRepository: f.services,
    );

    expect(errorOf(await useCase(testRefuel())), same(failure));
    verifyNever(() => refuels.add(testRefuel()));
  });
}
