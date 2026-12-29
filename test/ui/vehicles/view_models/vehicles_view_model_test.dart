import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_vehicles/data/repositories/vehicle_refuel_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_reminder_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/delete_vehicle_error.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/save_vehicle_error.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_refuel.dart';
import 'package:my_vehicles/domain/models/vehicle_service.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/ui/vehicles/view_models/vehicles_view_model.dart';
import 'package:my_vehicles/utils/result.dart';

class _MockVehicleRepository extends Mock implements VehicleRepository {}

Vehicle _vehicle({
  String id = '',
  String plate = 'AA000AA',
  String brand = 'Fiat',
  String model = '500',
}) => Vehicle(
  id: id,
  plateNumber: plate,
  brand: brand,
  model: model,
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
  purchaseOdometer: 1000,
);

VehicleRefuel _refuel(String vehicleId, {int? odometer}) => VehicleRefuel(
  id: '',
  vehicleId: vehicleId,
  date: DateTime.utc(2024, 1, 15),
  unitPrice: 1.85,
  liters: 40,
  totalPrice: 74,
  odometer: odometer,
);

VehicleService _service(String vehicleId, {int? odometer}) => VehicleService(
  id: '',
  vehicleId: vehicleId,
  vehicleServiceTypeId: 't1',
  date: DateTime.utc(2024, 1, 15),
  amount: 120,
  odometer: odometer,
);

VehicleServiceReminder _reminder(String vehicleId) => VehicleServiceReminder(
  id: '',
  vehicleId: vehicleId,
  vehicleServiceTypeId: 't1',
  every: 10000,
  createdAt: DateTime.utc(2025),
);

T _ok<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Error(:final error) => throw StateError('expected Ok, got $error'),
};

void main() {
  setUpAll(() => registerFallbackValue(_vehicle()));

  late AppDatabase db;
  late VehicleRepositoryLocal vehicles;
  late VehicleRefuelRepositoryLocal refuels;
  late VehicleServiceRepositoryLocal services;
  late VehicleServiceReminderRepositoryLocal reminders;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    vehicles = VehicleRepositoryLocal(database: db);
    refuels = VehicleRefuelRepositoryLocal(database: db);
    services = VehicleServiceRepositoryLocal(database: db);
    reminders = VehicleServiceReminderRepositoryLocal(database: db);
  });

  tearDown(() => db.close());

  VehiclesViewModel newViewModel({
    VehicleRepository? vehicleRepository,
    int pageSize = 20,
  }) {
    final viewModel = VehiclesViewModel(
      vehicleRepository: vehicleRepository ?? vehicles,
      refuelRepository: refuels,
      serviceRepository: services,
      pageSize: pageSize,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  Future<String> addVehicle({String plate = 'AA000AA'}) async =>
      _ok(await vehicles.add(_vehicle(plate: plate))).id;

  group('lists', () {
    test('start empty and loading, then hold the stored vehicles', () async {
      await addVehicle();
      final viewModel = newViewModel();
      expect(viewModel.vehicles, isEmpty);
      expect(viewModel.loading, isTrue);
      expect(viewModel.allVehicles, isEmpty);

      await pumpEventQueue();

      expect(viewModel.loading, isFalse);
      expect(viewModel.vehicles.single.plateNumber, 'AA000AA');
      expect(viewModel.allVehicles.single.plateNumber, 'AA000AA');
      expect(
        () => viewModel.allVehicles.add(_vehicle()),
        throwsUnsupportedError,
      );
    });

    test('vehicles are paged; loadMore grows the page', () async {
      for (final plate in ['A1', 'A2', 'A3']) {
        await addVehicle(plate: plate);
      }
      final viewModel = newViewModel(pageSize: 2);
      await pumpEventQueue();
      expect(viewModel.vehicles, hasLength(2));
      expect(viewModel.hasMore, isTrue);
      expect(viewModel.allVehicles, hasLength(3));

      viewModel.loadMore();
      await pumpEventQueue();

      expect(viewModel.vehicles, hasLength(3));
      expect(viewModel.hasMore, isFalse);
    });

    test(
      'refuel count, service count and current odometer per vehicle',
      () async {
        final id = await addVehicle();
        final other = await addVehicle(plate: 'BB111BB');
        await refuels.add(_refuel(id, odometer: 12000));
        await refuels.add(_refuel(id));
        await services.add(_service(id, odometer: 15000));
        await refuels.add(_refuel(other, odometer: 3000));
        final viewModel = newViewModel();
        await pumpEventQueue();

        expect(viewModel.refuelCountOf(id), 2);
        expect(viewModel.serviceCountOf(id), 1);
        expect(viewModel.currentOdometerOf(id), 15000);
        expect(viewModel.refuelCountOf(other), 1);
        expect(viewModel.serviceCountOf(other), 0);
        expect(viewModel.currentOdometerOf(other), 3000);
      },
    );

    test(
      'current odometer ignores the purchase odometer, as in Kotlin',
      () async {
        final id = await addVehicle();
        final viewModel = newViewModel();
        await pumpEventQueue();

        expect(viewModel.currentOdometerOf(id), isNull);
        expect(viewModel.refuelCountOf(id), 0);
      },
    );

    test('stats follow new records live and notify', () async {
      final id = await addVehicle();
      final viewModel = newViewModel();
      await pumpEventQueue();
      var notified = 0;
      viewModel.addListener(() => notified++);

      await refuels.add(_refuel(id, odometer: 20000));
      await pumpEventQueue();

      expect(viewModel.refuelCountOf(id), 1);
      expect(viewModel.currentOdometerOf(id), 20000);
      expect(notified, greaterThan(0));
    });

    test('a stream error is exposed in error', () async {
      final failing = _MockVehicleRepository();
      when(() => failing.watchPage(limit: any(named: 'limit')))
          .thenAnswer((_) => Stream.error(Exception('page')));
      when(failing.watchAll).thenAnswer((_) => Stream.error(Exception('all')));
      final viewModel = newViewModel(vehicleRepository: failing);
      await pumpEventQueue();

      expect(viewModel.error, isA<Exception>());
      expect(viewModel.error, isA<Exception>());
      expect(viewModel.loading, isFalse);
    });

    test('dispose cancels the subscriptions', () async {
      final id = await addVehicle();
      final viewModel = VehiclesViewModel(
        vehicleRepository: vehicles,
        refuelRepository: refuels,
        serviceRepository: services,
      );
      await pumpEventQueue();
      viewModel.dispose();

      // A notify after dispose would throw.
      await refuels.add(_refuel(id, odometer: 1));
      await vehicles.add(_vehicle(plate: 'CC222CC'));
      await pumpEventQueue();
    });
  });

  group('save', () {
    test('an empty id adds the vehicle', () async {
      final viewModel = newViewModel();
      await viewModel.save.execute(_vehicle());
      await pumpEventQueue();

      expect(viewModel.save.completed, isTrue);
      expect(viewModel.allVehicles.single.id, isNotEmpty);
    });

    test('a known id updates the vehicle; its own plate is fine', () async {
      final id = await addVehicle();
      final viewModel = newViewModel();
      await viewModel.save.execute(_vehicle(id: id, brand: 'Lancia'));
      await pumpEventQueue();

      expect(viewModel.save.completed, isTrue);
      expect(viewModel.allVehicles.single.brand, 'Lancia');
      expect(viewModel.allVehicles.single.id, id);
    });

    test('a duplicate plate on add fails with DuplicatePlateError', () async {
      await addVehicle();
      final viewModel = newViewModel();
      await viewModel.save.execute(_vehicle());

      expect(viewModel.save.error, isTrue);
      expect(
        (viewModel.save.result! as Error).error,
        isA<DuplicatePlateError>(),
      );
    });

    test('a duplicate plate on edit fails with DuplicatePlateError', () async {
      await addVehicle();
      final id = await addVehicle(plate: 'BB111BB');
      final viewModel = newViewModel();
      await viewModel.save.execute(_vehicle(id: id));

      expect(
        (viewModel.save.result! as Error).error,
        isA<DuplicatePlateError>(),
      );
    });

    test(
      'any other failure comes through as UnknownSaveVehicleError',
      () async {
        final failing = _MockVehicleRepository();
        when(() => failing.watchPage(limit: any(named: 'limit')))
            .thenAnswer((_) => const Stream.empty());
        when(failing.watchAll).thenAnswer((_) => const Stream.empty());
        when(() => failing.add(any())).thenAnswer(
          (_) async => Result.error(UnknownSaveVehicleError(Exception('disk'))),
        );
        final viewModel = newViewModel(vehicleRepository: failing);
        await viewModel.save.execute(_vehicle());

        expect(
          (viewModel.save.result! as Error).error,
          isA<UnknownSaveVehicleError>(),
        );
      },
    );
  });

  group('delete guard order', () {
    Future<Object?> deleteError(VehiclesViewModel viewModel, String id) async {
      await viewModel.delete.execute(id);
      return switch (viewModel.delete.result!) {
        Ok() => null,
        Error(:final error) => error,
      };
    }

    test('refuels + services + reminders -> VehicleHasRefuelsError', () async {
      final id = await addVehicle();
      await refuels.add(_refuel(id));
      await services.add(_service(id));
      await reminders.add(_reminder(id));

      expect(
        await deleteError(newViewModel(), id),
        isA<VehicleHasRefuelsError>(),
      );
    });

    test('services + reminders -> VehicleHasServicesError', () async {
      final id = await addVehicle();
      await services.add(_service(id));
      await reminders.add(_reminder(id));

      expect(
        await deleteError(newViewModel(), id),
        isA<VehicleHasServicesError>(),
      );
    });

    test('reminders only -> VehicleHasServiceRemindersError', () async {
      final id = await addVehicle();
      await reminders.add(_reminder(id));

      expect(
        await deleteError(newViewModel(), id),
        isA<VehicleHasServiceRemindersError>(),
      );
    });

    test('nothing referencing it -> the vehicle is deleted', () async {
      final id = await addVehicle();
      final viewModel = newViewModel();
      await pumpEventQueue();

      expect(await deleteError(viewModel, id), isNull);
      await pumpEventQueue();
      expect(viewModel.allVehicles, isEmpty);
      expect(viewModel.vehicles, isEmpty);
    });
  });
}
