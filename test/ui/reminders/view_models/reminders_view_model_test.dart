import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_vehicles/data/repositories/vehicle_refuel_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_reminder_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_reminder_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_type_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/domain/reminder_progress.dart';
import 'package:my_vehicles/ui/reminders/view_models/reminders_view_model.dart';
import 'package:my_vehicles/utils/result.dart';

import '../../../domain/use_cases/odometer_fixtures.dart';

class _MockReminderRepository extends Mock
    implements VehicleServiceReminderRepository {}

T _value<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Error(:final error) => throw StateError('unexpected $error'),
};

void main() {
  // The ViewModel listens to the app lifecycle through the binding.
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late VehicleRepositoryLocal vehicles;
  late VehicleServiceTypeRepositoryLocal types;
  late VehicleRefuelRepositoryLocal refuels;
  late VehicleServiceRepositoryLocal services;
  late VehicleServiceReminderRepositoryLocal reminders;
  late String fiat;
  late String panda;
  late String oil;
  // 31 January 2025, the device's local date the ViewModel reads.
  late int today;

  RemindersViewModel build({
    VehicleServiceReminderRepository? reminderRepository,
    int pageSize = 20,
    bool loadAllPages = false,
    String? initialVehicleFilter,
  }) {
    final viewModel = RemindersViewModel(
      initialVehicleFilter: initialVehicleFilter,
      today: () => today,
      reminderRepository: reminderRepository ?? reminders,
      vehicleRepository: vehicles,
      serviceTypeRepository: types,
      refuelRepository: refuels,
      serviceRepository: services,
      pageSize: pageSize,
      loadAllPages: loadAllPages,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  VehicleServiceReminder reminder(String vehicleId, {int every = 10000}) =>
      VehicleServiceReminder(
        id: '',
        vehicleId: vehicleId,
        vehicleServiceTypeId: oil,
        every: every,
        createdAt: DateTime.utc(2025),
      );

  /// A time-only reminder created on 1 January 2025, every [months].
  VehicleServiceReminder monthly(String vehicleId, {int months = 1}) =>
      VehicleServiceReminder(
        id: '',
        vehicleId: vehicleId,
        vehicleServiceTypeId: oil,
        interval: ReminderInterval(value: months, unit: IntervalUnit.months),
        createdAt: DateTime.utc(2025),
      );

  setUp(() async {
    today = toEpochDay(DateTime.utc(2025, 1, 31));
    db = AppDatabase(NativeDatabase.memory());
    vehicles = VehicleRepositoryLocal(database: db);
    types = VehicleServiceTypeRepositoryLocal(database: db);
    refuels = VehicleRefuelRepositoryLocal(database: db);
    services = VehicleServiceRepositoryLocal(database: db);
    reminders = VehicleServiceReminderRepositoryLocal(database: db);
    fiat = _value(await vehicles.add(testVehicle())).id;
    panda = _value(
      await vehicles.add(testVehicle().copyWith(plateNumber: 'BB111BB')),
    ).id;
    oil = _value(
      await types.add(
        const VehicleServiceType(id: '', icon: 'mdi-oil', label: 'Olio'),
      ),
    ).id;
  });

  tearDown(() => db.close());

  test('lists reminders, vehicles and service types live', () async {
    final viewModel = build();
    expect(viewModel.loading, isTrue);
    expect(viewModel.reminders, isEmpty);

    await pumpEventQueue();
    expect(viewModel.loading, isFalse);
    expect(
      viewModel.allVehicles.map((v) => v.id),
      unorderedEquals([fiat, panda]),
    );
    expect(viewModel.serviceTypes.map((t) => t.label), ['Olio']);
    expect(viewModel.vehicleFilter, isNull);

    await reminders.add(reminder(fiat));
    await pumpEventQueue();
    expect(viewModel.reminders.single.vehicleId, fiat);
  });

  test('pages through the reminders with loadMore', () async {
    for (var i = 1; i <= 3; i++) {
      await reminders.add(reminder(fiat, every: i * 1000));
    }
    final viewModel = build(pageSize: 2);
    await pumpEventQueue();
    expect(viewModel.reminders, hasLength(2));
    expect(viewModel.hasMore, isTrue);

    viewModel.loadMore();
    await pumpEventQueue();
    expect(viewModel.reminders, hasLength(3));
    expect(viewModel.hasMore, isFalse);
  });

  test('loadAllPages loads every page without loadMore', () async {
    for (var i = 1; i <= 5; i++) {
      await reminders.add(reminder(fiat, every: i * 1000));
    }
    final viewModel = build(pageSize: 2, loadAllPages: true);
    await pumpEventQueue();
    expect(viewModel.reminders, hasLength(5));
    expect(viewModel.hasMore, isFalse);

    await reminders.add(reminder(panda));
    await pumpEventQueue();
    expect(viewModel.reminders, hasLength(6), reason: 'keeps up live');
  });

  test('vehicleById and typeById index the live lists', () async {
    final viewModel = build();
    expect(viewModel.vehiclesLoading, isTrue);
    expect(viewModel.serviceTypesLoading, isTrue);
    await pumpEventQueue();
    expect(viewModel.vehiclesLoading, isFalse);
    expect(viewModel.serviceTypesLoading, isFalse);
    expect(viewModel.vehicleById.keys, unorderedEquals([fiat, panda]));
    expect(viewModel.typeById[oil]?.label, 'Olio');
    final byId = viewModel.vehicleById;
    expect(viewModel.vehicleById, same(byId), reason: 'cached');
  });

  group('vehicle filter', () {
    test('lists only the chosen vehicle, null for all', () async {
      await reminders.add(reminder(fiat));
      await reminders.add(reminder(panda));
      final viewModel = build();
      await pumpEventQueue();
      expect(viewModel.reminders, hasLength(2));

      viewModel.setVehicleFilter(panda);
      expect(viewModel.vehicleFilter, panda);
      expect(viewModel.loading, isTrue, reason: 'restarts from page one');
      await pumpEventQueue();
      expect(viewModel.reminders.map((r) => r.vehicleId), [panda]);

      viewModel.setVehicleFilter(null);
      await pumpEventQueue();
      expect(viewModel.reminders, hasLength(2));
    });

    test('starts filtered on initialVehicleFilter', () async {
      await reminders.add(reminder(fiat));
      await reminders.add(reminder(panda));
      final viewModel = build(initialVehicleFilter: panda);
      expect(viewModel.vehicleFilter, panda);

      await pumpEventQueue();
      expect(viewModel.vehicleFilter, panda);
      expect(viewModel.reminders.map((r) => r.vehicleId), [panda]);
    });

    test(
      'an initialVehicleFilter no vehicle has lists every vehicle',
      () async {
        await reminders.add(reminder(fiat));
        await reminders.add(reminder(panda));
        final viewModel = build(initialVehicleFilter: 'gone');

        await pumpEventQueue();
        expect(viewModel.vehicleFilter, isNull);
        expect(viewModel.reminders, hasLength(2));
      },
    );

    test('deleting the filtered vehicle resets the filter', () async {
      await reminders.add(reminder(fiat));
      final viewModel = build();
      await pumpEventQueue();
      viewModel.setVehicleFilter(panda);
      await pumpEventQueue();
      expect(viewModel.reminders, isEmpty);

      await vehicles.delete(panda);
      await pumpEventQueue();

      expect(viewModel.vehicleFilter, isNull);
      expect(viewModel.reminders, hasLength(1));
    });

    test('a swap cancels the previous query and restarts', () async {
      final repository = _MockReminderRepository();
      final controllers =
          <String?, StreamController<List<VehicleServiceReminder>>>{};
      final limits = <String?, List<int>>{};
      when(
        () => repository.watchPage(
          vehicleId: any(named: 'vehicleId'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((invocation) {
        final vehicleId = invocation.namedArguments[#vehicleId] as String?;
        final limit = invocation.namedArguments[#limit] as int;
        (limits[vehicleId] ??= []).add(limit);
        final controller = StreamController<List<VehicleServiceReminder>>();
        addTearDown(controller.close);
        controllers[vehicleId] = controller;
        return controller.stream;
      });
      final viewModel = build(reminderRepository: repository, pageSize: 1);
      controllers[null]!.add([reminder(fiat)]);
      await pumpEventQueue();
      viewModel.loadMore();
      await pumpEventQueue();
      expect(limits[null], [1, 2]);

      viewModel.setVehicleFilter(panda);
      await pumpEventQueue();

      expect(controllers[null]!.hasListener, isFalse);
      expect(controllers[panda]!.hasListener, isTrue);
      expect(limits[panda], [1], reason: 'the new query starts at page one');
      expect(viewModel.reminders, isEmpty);

      viewModel.setVehicleFilter(panda);
      expect(limits[panda], [1], reason: 'the same filter is a no-op');
    });
  });

  group('progress', () {
    test('follows new refuels and services live', () async {
      final stored = _value(await reminders.add(reminder(fiat)));
      final viewModel = build();
      await pumpEventQueue();
      expect(
        viewModel.progressFor(stored),
        ReminderProgress(
          km: KmProgress.compute(
            currentOdometer: 0,
            lastServiceOdometer: 0,
            every: 10000,
          ),
        ),
      );
      expect(viewModel.anyOverdue, isFalse);

      await refuels.add(testRefuel(vehicleId: fiat, odometer: 4000));
      await pumpEventQueue();
      expect(viewModel.progressFor(stored).km?.currentOdometer, 4000);
      expect(viewModel.progressFor(stored).progress, closeTo(0.4, 1e-9));

      await services.add(
        testService(
          vehicleId: fiat,
          odometer: 6000,
        ).copyWith(vehicleServiceTypeId: oil),
      );
      await pumpEventQueue();
      final progress = viewModel.progressFor(stored).km!;
      expect(progress.currentOdometer, 6000);
      expect(progress.lastServiceOdometer, 6000);
      expect(progress.recommendedOdometer, 16000);
      expect(progress.isOverdue, isFalse);
    });

    test('counts a time reminder on the injected today', () async {
      final stored = _value(await reminders.add(monthly(fiat)));
      final viewModel = build();
      await pumpEventQueue();

      final time = viewModel.progressFor(stored).time!;
      expect(time.dueDate, DateTime.utc(2025, 2));
      expect(time.daysLeft, 1);
      expect(viewModel.progressFor(stored).status, ReminderStatus.dueSoon);
      expect(viewModel.overdueCount, 0);
    });

    test('anchors a time reminder on the vehicle purchase date', () async {
      final bought = _value(
        await vehicles.add(
          testVehicle().copyWith(
            plateNumber: 'CC222CC',
            purchaseDate: () => DateTime.utc(2024, 12, 15),
          ),
        ),
      ).id;
      final stored = _value(await reminders.add(monthly(bought)));
      final viewModel = build();
      await pumpEventQueue();

      expect(
        viewModel.progressFor(stored).time!.dueDate,
        DateTime.utc(2025, 1, 15),
      );
      expect(viewModel.anyOverdue, isTrue);
    });

    test('anyOverdue once a loaded reminder reaches its odometer', () async {
      await reminders.add(reminder(fiat, every: 5000));
      await reminders.add(reminder(panda, every: 5000));
      final viewModel = build();
      await pumpEventQueue();
      expect(viewModel.anyOverdue, isFalse);

      await refuels.add(testRefuel(vehicleId: panda, odometer: 5000));
      await pumpEventQueue();
      expect(viewModel.anyOverdue, isTrue, reason: 'reaching it exactly');

      viewModel.setVehicleFilter(fiat);
      await pumpEventQueue();
      expect(
        viewModel.anyOverdue,
        isFalse,
        reason: 'only the reminders listed count',
      );
    });
  });

  group('day change', () {
    test('refreshToday recomputes once the day has changed', () async {
      final stored = _value(await reminders.add(monthly(fiat)));
      final viewModel = build();
      await pumpEventQueue();
      expect(viewModel.anyOverdue, isFalse);
      var notified = 0;
      viewModel.addListener(() => notified++);

      viewModel.refreshToday();
      expect(notified, 0, reason: 'same day: nothing to recompute');

      today++; // 1 February: the due day itself.
      viewModel.refreshToday();
      expect(notified, 1);
      expect(viewModel.progressFor(stored).isOverdue, isTrue);
      expect(viewModel.anyOverdue, isTrue);
      expect(viewModel.overdueCount, 1);
      expect(viewModel.remindersByUrgency.single.id, stored.id);
    });

    test('the app coming back to the foreground refreshes today', () async {
      final binding = TestWidgetsFlutterBinding.instance
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final stored = _value(await reminders.add(monthly(fiat)));
      final viewModel = build();
      await pumpEventQueue();
      expect(viewModel.progressFor(stored).isOverdue, isFalse);

      today += 3;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      expect(
        viewModel.progressFor(stored).isOverdue,
        isFalse,
        reason: 'not yet resumed',
      );
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

      expect(viewModel.progressFor(stored).time!.overdueByDays, 2);
      expect(viewModel.overdueCount, 1);
    });
  });

  test('overdueCount and remindersByUrgency rank overdue first', () async {
    final ok = _value(await reminders.add(reminder(fiat, every: 50000)));
    final soon = _value(await reminders.add(reminder(fiat, every: 11000)));
    final overdue = _value(await reminders.add(reminder(panda, every: 5000)));
    final viewModel = build();
    await pumpEventQueue();
    expect(viewModel.overdueCount, 0);

    await refuels.add(testRefuel(vehicleId: fiat, odometer: 10000));
    await refuels.add(testRefuel(vehicleId: panda, odometer: 6000));
    await pumpEventQueue();
    expect(viewModel.overdueCount, 1);
    expect(viewModel.remindersByUrgency.map((r) => r.id), [
      overdue.id,
      soon.id,
      ok.id,
    ]);
    expect(viewModel.reminders.map((r) => r.id).toSet(), {
      ok.id,
      soon.id,
      overdue.id,
    }, reason: 'the list itself keeps the repository order');
    expect(
      viewModel.remindersByUrgency,
      same(viewModel.remindersByUrgency),
      reason: 'sorted once per change',
    );

    final before = viewModel.remindersByUrgency;
    await refuels.add(testRefuel(vehicleId: fiat, odometer: 11500));
    await pumpEventQueue();
    expect(viewModel.overdueCount, 2);
    expect(viewModel.remindersByUrgency, isNot(same(before)));
    expect(viewModel.remindersByUrgency.last.id, ok.id);
  });

  test('a mixed reminder ranks by its more urgent threshold', () async {
    // Half of its km, but 1 day from its 1-month due date (1 February).
    final mixed = _value(
      await reminders.add(monthly(fiat).copyWith(every: 10000)),
    );
    final half = _value(await reminders.add(reminder(fiat)));
    await refuels.add(testRefuel(vehicleId: fiat, odometer: 5000));
    final viewModel = build();
    await pumpEventQueue();
    expect(viewModel.progressFor(mixed).km!.progress, closeTo(0.5, 1e-9));
    expect(viewModel.remindersByUrgency.map((r) => r.id), [mixed.id, half.id]);

    today++;
    viewModel.refreshToday();
    expect(viewModel.overdueCount, 1, reason: 'due by time, not by km');
    expect(viewModel.remindersByUrgency.first.id, mixed.id);
  });

  test('add, edit and delete go through the repository', () async {
    final viewModel = build();

    await viewModel.add.execute(reminder(fiat));
    await pumpEventQueue();
    final stored = _value(viewModel.add.result!);
    expect(stored.id, isNotEmpty);
    expect(viewModel.reminders, [stored]);

    await viewModel.edit.execute(stored.copyWith(every: 15000));
    await pumpEventQueue();
    expect(viewModel.edit.completed, isTrue);
    expect(viewModel.reminders.single.every, 15000);

    await viewModel.delete.execute(stored.id);
    await pumpEventQueue();
    expect(viewModel.delete.completed, isTrue);
    expect(viewModel.reminders, isEmpty);
  });

  test('repository errors surface as Error', () async {
    final repository = _MockReminderRepository();
    final controller = StreamController<List<VehicleServiceReminder>>();
    addTearDown(controller.close);
    when(
      () => repository.watchPage(
        vehicleId: any(named: 'vehicleId'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) => controller.stream);
    when(() => repository.delete('r1'))
        .thenAnswer((_) async => Result.error(Exception('disk full')));
    final viewModel = build(reminderRepository: repository);

    await viewModel.delete.execute('r1');
    expect(viewModel.delete.error, isTrue);

    controller.addError(Exception('broken stream'));
    await pumpEventQueue();
    expect(viewModel.error, isA<Exception>());
    expect(viewModel.loading, isFalse);
  });

  test('dispose cancels every subscription', () async {
    final repository = _MockReminderRepository();
    final controller = StreamController<List<VehicleServiceReminder>>();
    addTearDown(controller.close);
    when(
      () => repository.watchPage(
        vehicleId: any(named: 'vehicleId'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) => controller.stream);
    RemindersViewModel(
      reminderRepository: repository,
      vehicleRepository: vehicles,
      serviceTypeRepository: types,
      refuelRepository: refuels,
      serviceRepository: services,
    ).dispose();
    await pumpEventQueue();

    expect(controller.hasListener, isFalse);
  });
}
