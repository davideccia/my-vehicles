import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_vehicles/data/repositories/vehicle_refuel_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository.dart';
import 'package:my_vehicles/domain/models/save_record_error.dart';
import 'package:my_vehicles/domain/models/vehicle_count.dart';
import 'package:my_vehicles/domain/models/vehicle_max_odometer.dart';
import 'package:my_vehicles/domain/models/vehicle_refuel.dart';
import 'package:my_vehicles/domain/use_cases/add_refuel_use_case.dart';
import 'package:my_vehicles/ui/refuels/view_models/refuels_view_model.dart';
import 'package:my_vehicles/utils/result.dart';

import '../../../data/repositories/result_helpers.dart';
import '../../../domain/use_cases/odometer_fixtures.dart';

/// Delegates to a real repository and records every page query and every
/// cancelled page subscription as `(vehicleId, limit)`.
class _SpyRefuelRepository implements VehicleRefuelRepository {
  _SpyRefuelRepository(this._inner);

  final VehicleRefuelRepository _inner;
  final requested = <(String?, int)>[];
  final cancelled = <(String?, int)>[];

  @override
  Stream<List<VehicleRefuel>> watchPage({
    String? vehicleId,
    required int limit,
  }) {
    requested.add((vehicleId, limit));
    final source = _inner.watchPage(vehicleId: vehicleId, limit: limit);
    StreamSubscription<List<VehicleRefuel>>? subscription;
    late final StreamController<List<VehicleRefuel>> controller;
    controller = StreamController(
      onListen: () => subscription = source.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      ),
      onCancel: () {
        cancelled.add((vehicleId, limit));
        return subscription?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Stream<List<VehicleCount>> watchCountByVehicle() =>
      _inner.watchCountByVehicle();

  @override
  Stream<List<VehicleMaxOdometer>> watchMaxOdometerByVehicle() =>
      _inner.watchMaxOdometerByVehicle();

  @override
  Future<Result<int?>> getMaxOdometerForVehicle(String vehicleId) =>
      _inner.getMaxOdometerForVehicle(vehicleId);

  @override
  Future<Result<VehicleRefuel>> add(VehicleRefuel refuel) => _inner.add(refuel);

  @override
  Future<Result<void>> update(VehicleRefuel refuel) => _inner.update(refuel);

  @override
  Future<Result<void>> delete(String id) => _inner.delete(id);
}

class _MockRefuelRepository extends Mock implements VehicleRefuelRepository {}

class _MockVehicleRepository extends Mock implements VehicleRepository {}

void main() {
  late OdometerFixture f;
  late _SpyRefuelRepository refuels;
  late RefuelsViewModel vm;

  RefuelsViewModel buildViewModel({int pageSize = 20}) => RefuelsViewModel(
    refuelRepository: refuels,
    vehicleRepository: f.vehicles,
    addRefuelUseCase: AddRefuelUseCase(
      vehicleRepository: f.vehicles,
      refuelRepository: refuels,
      serviceRepository: f.services,
    ),
    pageSize: pageSize,
  );

  setUp(() {
    f = OdometerFixture();
    refuels = _SpyRefuelRepository(f.refuels);
  });

  tearDown(() async {
    vm.dispose();
    await f.db.close();
  });

  test('lists every refuel and every vehicle', () async {
    final vehicle = okValue(await f.vehicles.add(testVehicle()));
    okValue(await f.refuels.add(testRefuel(vehicleId: vehicle.id)));
    vm = buildViewModel();
    expect(vm.loading, isTrue);
    expect(vm.vehiclesLoading, isTrue);

    await pumpEventQueue();

    expect(vm.loading, isFalse);
    expect(vm.vehiclesLoading, isFalse);
    expect(vm.vehicleFilter, isNull);
    expect(vm.refuels, hasLength(1));
    expect(vm.allVehicles, [vehicle]);
    expect(() => vm.refuels.clear(), throwsUnsupportedError);
  });

  test('filter swap cancels the previous query and restarts', () async {
    for (final odometer in [1, 2, 3]) {
      okValue(await f.refuels.add(testRefuel(odometer: odometer)));
    }
    okValue(await f.refuels.add(testRefuel(vehicleId: 'v2')));
    vm = buildViewModel(pageSize: 2);
    await pumpEventQueue();
    vm.loadMore();
    await pumpEventQueue();
    expect(vm.refuels, hasLength(4));

    vm.setVehicleFilter('v2');
    await pumpEventQueue();

    expect(vm.vehicleFilter, 'v2');
    expect(refuels.requested.last, ('v2', 2));
    expect(refuels.cancelled, containsAll([(null, 2), (null, 4)]));
    expect(vm.refuels.map((r) => r.vehicleId), ['v2']);
    expect(vm.hasMore, isFalse);

    vm.setVehicleFilter(null);
    await pumpEventQueue();

    expect(refuels.requested.last, (null, 2));
    expect(refuels.cancelled, contains(('v2', 2)));
    expect(vm.refuels, hasLength(2));
    expect(vm.hasMore, isTrue);
  });

  test('deleting the filtered vehicle resets the filter', () async {
    final vehicle = okValue(await f.vehicles.add(testVehicle()));
    okValue(await f.refuels.add(testRefuel(vehicleId: vehicle.id)));
    final other = okValue(
      await f.vehicles.add(testVehicle().copyWith(plateNumber: 'BB111BB')),
    );
    vm = buildViewModel();
    await pumpEventQueue();
    vm.setVehicleFilter(other.id);
    await pumpEventQueue();
    expect(vm.refuels, isEmpty);

    okValue(await f.vehicles.delete(other.id));
    await pumpEventQueue();

    expect(vm.vehicleFilter, isNull);
    expect(vm.refuels, hasLength(1));
  });

  test('add stores the refuel and the list updates', () async {
    vm = buildViewModel();
    await pumpEventQueue();

    await vm.add.execute(testRefuel());
    await pumpEventQueue();

    final stored = okValue(vm.add.result!);
    expect(vm.add.completed, isTrue);
    expect(vm.refuels, [stored]);
  });

  test('add below the max odometer fails with OdometerTooLowError', () async {
    okValue(await f.refuels.add(testRefuel(odometer: 15000)));
    vm = buildViewModel();
    await pumpEventQueue();

    await vm.add.execute(testRefuel(odometer: 10000));
    await pumpEventQueue();

    expect(vm.add.error, isTrue);
    expect(errorOf(vm.add.result!), const OdometerTooLowError(15000));
    expect(vm.refuels, hasLength(1));
  });

  test('edit does not check the odometer', () async {
    okValue(await f.refuels.add(testRefuel(odometer: 15000)));
    final latest = okValue(await f.refuels.add(testRefuel(odometer: 20000)));
    vm = buildViewModel();
    await pumpEventQueue();

    final edited = latest.copyWith(odometer: () => 5000);
    await vm.edit.execute(edited);
    await pumpEventQueue();

    expect(vm.edit.completed, isTrue);
    expect(vm.refuels, contains(edited));
  });

  test('delete removes the refuel', () async {
    final refuel = okValue(await f.refuels.add(testRefuel()));
    vm = buildViewModel();
    await pumpEventQueue();

    await vm.delete.execute(refuel.id);
    await pumpEventQueue();

    expect(vm.delete.completed, isTrue);
    expect(vm.refuels, isEmpty);
  });

  group('errors', () {
    late _MockRefuelRepository mockRefuels;
    late _MockVehicleRepository mockVehicles;

    setUp(() {
      mockRefuels = _MockRefuelRepository();
      mockVehicles = _MockVehicleRepository();
      when(
        () => mockRefuels.watchPage(
          vehicleId: any(named: 'vehicleId'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) => Stream.error(Exception('query failed')));
      when(mockVehicles.watchAll)
          .thenAnswer((_) => Stream.error(Exception('vehicles failed')));
      vm = RefuelsViewModel(
        refuelRepository: mockRefuels,
        vehicleRepository: mockVehicles,
        addRefuelUseCase: AddRefuelUseCase(
          vehicleRepository: mockVehicles,
          refuelRepository: mockRefuels,
          serviceRepository: f.services,
        ),
      );
    });

    test('stream errors are exposed', () async {
      await pumpEventQueue();

      expect(vm.loading, isFalse);
      expect(vm.error, isA<Exception>());
      expect(vm.vehiclesError, isA<Exception>());
      expect(vm.vehiclesLoading, isFalse);
      expect(vm.allVehicles, isEmpty);
    });

    test('a repository failure surfaces as the command Error', () async {
      final failure = Exception('delete failed');
      when(() => mockRefuels.delete(any()))
          .thenAnswer((_) async => Result.error(failure));
      final editFailure = Exception('update failed');
      when(() => mockRefuels.update(testRefuel()))
          .thenAnswer((_) async => Result.error(editFailure));

      await vm.delete.execute('r1');
      await vm.edit.execute(testRefuel());

      expect(vm.delete.error, isTrue);
      expect(errorOf(vm.delete.result!), failure);
      expect(errorOf(vm.edit.result!), editFailure);
    });
  });
}
