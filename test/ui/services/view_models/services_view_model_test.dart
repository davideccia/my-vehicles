import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_type_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_type_repository_local.dart';
import 'package:my_vehicles/domain/models/save_record_error.dart';
import 'package:my_vehicles/domain/models/service_type_last_service.dart';
import 'package:my_vehicles/domain/models/vehicle_count.dart';
import 'package:my_vehicles/domain/models/vehicle_max_odometer.dart';
import 'package:my_vehicles/domain/models/vehicle_service.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/domain/use_cases/add_service_use_case.dart';
import 'package:my_vehicles/ui/services/view_models/services_view_model.dart';
import 'package:my_vehicles/utils/result.dart';

import '../../../data/repositories/result_helpers.dart';
import '../../../domain/use_cases/odometer_fixtures.dart';

/// Delegates to a real repository and records every page query and every
/// cancelled page subscription as `(vehicleId, limit)`.
class _SpyServiceRepository implements VehicleServiceRepository {
  _SpyServiceRepository(this._inner);

  final VehicleServiceRepository _inner;
  final requested = <(String?, int)>[];
  final cancelled = <(String?, int)>[];

  @override
  Stream<List<VehicleService>> watchPage({
    String? vehicleId,
    required int limit,
  }) {
    requested.add((vehicleId, limit));
    final source = _inner.watchPage(vehicleId: vehicleId, limit: limit);
    StreamSubscription<List<VehicleService>>? subscription;
    late final StreamController<List<VehicleService>> controller;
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
  Stream<List<ServiceTypeLastService>> watchLastServiceByVehicleAndType() =>
      _inner.watchLastServiceByVehicleAndType();

  @override
  Future<Result<int?>> getMaxOdometerForVehicle(String vehicleId) =>
      _inner.getMaxOdometerForVehicle(vehicleId);

  @override
  Future<Result<VehicleService>> add(VehicleService service) =>
      _inner.add(service);

  @override
  Future<Result<void>> update(VehicleService service) => _inner.update(service);

  @override
  Future<Result<void>> delete(String id) => _inner.delete(id);
}

class _MockServiceRepository extends Mock implements VehicleServiceRepository {}

class _MockVehicleRepository extends Mock implements VehicleRepository {}

class _MockServiceTypeRepository extends Mock
    implements VehicleServiceTypeRepository {}

void main() {
  late OdometerFixture f;
  late _SpyServiceRepository services;
  late VehicleServiceTypeRepositoryLocal serviceTypes;
  late ServicesViewModel vm;

  ServicesViewModel buildViewModel({int pageSize = 20}) => ServicesViewModel(
    serviceRepository: services,
    vehicleRepository: f.vehicles,
    serviceTypeRepository: serviceTypes,
    addServiceUseCase: AddServiceUseCase(
      vehicleRepository: f.vehicles,
      refuelRepository: f.refuels,
      serviceRepository: services,
    ),
    pageSize: pageSize,
  );

  setUp(() {
    f = OdometerFixture();
    services = _SpyServiceRepository(f.services);
    serviceTypes = VehicleServiceTypeRepositoryLocal(database: f.db);
  });

  tearDown(() async {
    vm.dispose();
    await f.db.close();
  });

  test('lists every service, vehicle and service type', () async {
    final vehicle = okValue(await f.vehicles.add(testVehicle()));
    final type = okValue(
      await serviceTypes.add(
        const VehicleServiceType(id: '', icon: 'mdi-oil', label: 'Oil'),
      ),
    );
    okValue(await f.services.add(testService(vehicleId: vehicle.id)));
    vm = buildViewModel();
    expect(vm.loading, isTrue);
    expect(vm.vehiclesLoading, isTrue);
    expect(vm.serviceTypesLoading, isTrue);

    await pumpEventQueue();

    expect(vm.loading, isFalse);
    expect(vm.vehiclesLoading, isFalse);
    expect(vm.serviceTypesLoading, isFalse);
    expect(vm.vehicleFilter, isNull);
    expect(vm.services, hasLength(1));
    expect(vm.allVehicles, [vehicle]);
    expect(vm.serviceTypes, [type]);
    expect(vm.vehicleById, {vehicle.id: vehicle});
    expect(vm.typeById, {type.id: type});
    expect(() => vm.services.clear(), throwsUnsupportedError);
  });

  test('filter swap cancels the previous query and restarts', () async {
    for (final odometer in [1, 2, 3]) {
      okValue(await f.services.add(testService(odometer: odometer)));
    }
    okValue(await f.services.add(testService(vehicleId: 'v2')));
    vm = buildViewModel(pageSize: 2);
    await pumpEventQueue();
    vm.loadMore();
    await pumpEventQueue();
    expect(vm.services, hasLength(4));

    vm.setVehicleFilter('v2');
    await pumpEventQueue();

    expect(vm.vehicleFilter, 'v2');
    expect(services.requested.last, ('v2', 2));
    expect(services.cancelled, containsAll([(null, 2), (null, 4)]));
    expect(vm.services.map((r) => r.vehicleId), ['v2']);
    expect(vm.hasMore, isFalse);

    vm.setVehicleFilter(null);
    await pumpEventQueue();

    expect(services.requested.last, (null, 2));
    expect(services.cancelled, contains(('v2', 2)));
    expect(vm.services, hasLength(2));
    expect(vm.hasMore, isTrue);
  });

  test('deleting the filtered vehicle resets the filter', () async {
    final vehicle = okValue(await f.vehicles.add(testVehicle()));
    okValue(await f.services.add(testService(vehicleId: vehicle.id)));
    final other = okValue(
      await f.vehicles.add(testVehicle().copyWith(plateNumber: 'BB111BB')),
    );
    vm = buildViewModel();
    await pumpEventQueue();
    vm.setVehicleFilter(other.id);
    await pumpEventQueue();
    expect(vm.services, isEmpty);

    okValue(await f.vehicles.delete(other.id));
    await pumpEventQueue();

    expect(vm.vehicleFilter, isNull);
    expect(vm.services, hasLength(1));
  });

  test('add stores the service and the list updates', () async {
    vm = buildViewModel();
    await pumpEventQueue();

    await vm.add.execute(testService());
    await pumpEventQueue();

    final stored = okValue(vm.add.result!);
    expect(vm.add.completed, isTrue);
    expect(vm.services, [stored]);
  });

  test('add below the max odometer fails with OdometerTooLowError', () async {
    okValue(await f.services.add(testService(odometer: 15000)));
    vm = buildViewModel();
    await pumpEventQueue();

    await vm.add.execute(testService(odometer: 10000));
    await pumpEventQueue();

    expect(vm.add.error, isTrue);
    expect(errorOf(vm.add.result!), const OdometerTooLowError(15000));
    expect(vm.services, hasLength(1));
  });

  test('edit does not check the odometer', () async {
    okValue(await f.services.add(testService(odometer: 15000)));
    final latest = okValue(await f.services.add(testService(odometer: 20000)));
    vm = buildViewModel();
    await pumpEventQueue();

    final edited = latest.copyWith(odometer: () => 5000);
    await vm.edit.execute(edited);
    await pumpEventQueue();

    expect(vm.edit.completed, isTrue);
    expect(vm.services, contains(edited));
  });

  test('delete removes the service', () async {
    final service = okValue(await f.services.add(testService()));
    vm = buildViewModel();
    await pumpEventQueue();

    await vm.delete.execute(service.id);
    await pumpEventQueue();

    expect(vm.delete.completed, isTrue);
    expect(vm.services, isEmpty);
  });

  group('errors', () {
    late _MockServiceRepository mockServices;
    late _MockVehicleRepository mockVehicles;
    late _MockServiceTypeRepository mockServiceTypes;

    setUp(() {
      mockServiceTypes = _MockServiceTypeRepository();
      when(mockServiceTypes.watchAll)
          .thenAnswer((_) => Stream.error(Exception('types failed')));
      mockServices = _MockServiceRepository();
      mockVehicles = _MockVehicleRepository();
      when(
        () => mockServices.watchPage(
          vehicleId: any(named: 'vehicleId'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) => Stream.error(Exception('query failed')));
      when(mockVehicles.watchAll)
          .thenAnswer((_) => Stream.error(Exception('vehicles failed')));
      vm = ServicesViewModel(
        serviceRepository: mockServices,
        vehicleRepository: mockVehicles,
        serviceTypeRepository: mockServiceTypes,
        addServiceUseCase: AddServiceUseCase(
          vehicleRepository: mockVehicles,
          refuelRepository: f.refuels,
          serviceRepository: mockServices,
        ),
      );
    });

    test('stream errors are exposed', () async {
      await pumpEventQueue();

      expect(vm.loading, isFalse);
      expect(vm.error, isA<Exception>());
      expect(vm.vehiclesError, isA<Exception>());
      expect(vm.allVehicles, isEmpty);
      expect(vm.serviceTypesError, isA<Exception>());
      expect(vm.serviceTypes, isEmpty);
    });

    test('a repository failure surfaces as the command Error', () async {
      final failure = Exception('delete failed');
      when(() => mockServices.delete(any()))
          .thenAnswer((_) async => Result.error(failure));
      final editFailure = Exception('update failed');
      when(() => mockServices.update(testService()))
          .thenAnswer((_) async => Result.error(editFailure));

      await vm.delete.execute('r1');
      await vm.edit.execute(testService());

      expect(vm.delete.error, isTrue);
      expect(errorOf(vm.delete.result!), failure);
      expect(errorOf(vm.edit.result!), editFailure);
    });
  });
}
