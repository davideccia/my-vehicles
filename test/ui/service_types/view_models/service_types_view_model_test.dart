import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_reminder_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_type_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_type_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/delete_service_type_error.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/ui/service_types/view_models/service_types_view_model.dart';
import 'package:my_vehicles/utils/result.dart';

import '../../../domain/use_cases/odometer_fixtures.dart';

class _MockServiceTypeRepository extends Mock
    implements VehicleServiceTypeRepository {}

const _oil = VehicleServiceType(id: '', icon: 'mdi-oil', label: 'Olio');

void main() {
  late AppDatabase db;
  late VehicleServiceTypeRepositoryLocal types;
  late ServiceTypesViewModel viewModel;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    types = VehicleServiceTypeRepositoryLocal(database: db);
    viewModel = ServiceTypesViewModel(serviceTypeRepository: types);
  });

  tearDown(() async {
    viewModel.dispose();
    await db.close();
  });

  Future<VehicleServiceType> addType([VehicleServiceType type = _oil]) async {
    await viewModel.add.execute(type);
    await pumpEventQueue();
    return (viewModel.add.result! as Ok<VehicleServiceType>).value;
  }

  test('starts empty, then lists the stored service types', () async {
    expect(viewModel.serviceTypes, isEmpty);
    expect(viewModel.loading, isTrue);
    await types.add(_oil);
    await pumpEventQueue();
    expect(viewModel.loading, isFalse);

    expect(viewModel.serviceTypes.map((t) => t.label), ['Olio']);
    expect(
      () => viewModel.serviceTypes.add(_oil),
      throwsUnsupportedError,
      reason: 'the exposed list is unmodifiable',
    );
  });

  test('add, edit and delete go through the repository', () async {
    final stored = await addType();
    expect(stored.id, isNotEmpty);
    expect(viewModel.serviceTypes, [stored]);

    await viewModel.edit.execute(stored.copyWith(label: 'Tagliando'));
    await pumpEventQueue();
    expect(viewModel.edit.completed, isTrue);
    expect(viewModel.serviceTypes.single.label, 'Tagliando');

    await viewModel.delete.execute(stored.id);
    await pumpEventQueue();
    expect(viewModel.delete.completed, isTrue);
    expect(viewModel.serviceTypes, isEmpty);
  });

  group('D4 deviation: delete guard surfaces through the command', () {
    late String vehicleId;

    setUp(() async {
      final result = await VehicleRepositoryLocal(database: db)
          .add(testVehicle());
      vehicleId = (result as Ok<Vehicle>).value.id;
    });

    test('services use the type', () async {
      final type = await addType();
      await VehicleServiceRepositoryLocal(database: db).add(
        testService(vehicleId: vehicleId)
            .copyWith(vehicleServiceTypeId: type.id),
      );

      await viewModel.delete.execute(type.id);

      expect(
        viewModel.delete.result,
        isA<Error<void>>().having(
          (e) => e.error,
          'error',
          isA<ServiceTypeHasServicesError>(),
        ),
      );
      await pumpEventQueue();
      expect(viewModel.serviceTypes, [type]);
    });

    test('reminders use the type', () async {
      final type = await addType();
      await VehicleServiceReminderRepositoryLocal(database: db).add(
        VehicleServiceReminder(
          id: '',
          vehicleId: vehicleId,
          vehicleServiceTypeId: type.id,
          every: 10000,
          createdAt: DateTime.utc(2025),
        ),
      );

      await viewModel.delete.execute(type.id);

      expect(
        viewModel.delete.result,
        isA<Error<void>>().having(
          (e) => e.error,
          'error',
          isA<ServiceTypeHasServiceRemindersError>(),
        ),
      );
    });
  });

  test('a repository failure surfaces as Error', () async {
    final repository = _MockServiceTypeRepository();
    final controller = StreamController<List<VehicleServiceType>>();
    addTearDown(controller.close);
    when(repository.watchAll).thenAnswer((_) => controller.stream);
    when(() => repository.add(_oil))
        .thenAnswer((_) async => Result.error(Exception('disk full')));
    final failing = ServiceTypesViewModel(serviceTypeRepository: repository);
    addTearDown(failing.dispose);

    await failing.add.execute(_oil);
    expect(failing.add.error, isTrue);

    controller.addError(Exception('broken stream'));
    await pumpEventQueue();
    expect(failing.error, isA<Exception>());
    expect(failing.loading, isFalse, reason: 'an error ends the first load');
    controller.add(const [_oil]);
    await pumpEventQueue();
    expect(failing.error, isNull);
    expect(failing.serviceTypes, [_oil]);
  });

  test('dispose cancels the subscription', () async {
    final repository = _MockServiceTypeRepository();
    final controller = StreamController<List<VehicleServiceType>>();
    addTearDown(controller.close);
    when(repository.watchAll).thenAnswer((_) => controller.stream);
    ServiceTypesViewModel(serviceTypeRepository: repository).dispose();
    await pumpEventQueue();

    expect(controller.hasListener, isFalse);
  });
}
