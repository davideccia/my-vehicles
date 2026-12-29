import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/reminder_notification_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_reminder_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_type_repository_local.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/app_settings.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/domain/reminder_notifications.dart';
import 'package:my_vehicles/domain/use_cases/reminder_notification_scheduler.dart';
import 'package:my_vehicles/routing/routes.dart';
import 'package:my_vehicles/utils/result.dart';

import '../../data/repositories/result_helpers.dart';
import '../../helpers/fake_notifications.dart';
import '../../ui/settings/settings_fakes.dart';
import 'odometer_fixtures.dart';

void main() {
  late OdometerFixture fixture;
  late VehicleServiceTypeRepositoryLocal types;
  late VehicleServiceReminderRepositoryLocal reminders;
  late FakeNotificationService service;
  late FakeSettingsRepository settings;
  late String vehicleId;
  late String oilId;
  // 29 December 2026, 09:00 local.
  late int today;

  ReminderNotificationScheduler build() {
    final scheduler = ReminderNotificationScheduler(
      vehicleRepository: fixture.vehicles,
      refuelRepository: fixture.refuels,
      serviceRepository: fixture.services,
      serviceTypeRepository: types,
      reminderRepository: reminders,
      settingsRepository: settings,
      notificationRepository: ReminderNotificationRepositoryLocal(
        service: service,
        payloadFor: Routes.serviceRemindersFor,
        clock: () => DateTime(2026, 12, 29, 9),
      ),
      today: () => today,
      debounce: Duration.zero,
    );
    addTearDown(scheduler.dispose);
    return scheduler;
  }

  /// A reminder every 10,000 km on the test vehicle's oil changes.
  Future<String> addKmReminder() async => okValue(
    await reminders.add(
      VehicleServiceReminder(
        id: '',
        vehicleId: vehicleId,
        vehicleServiceTypeId: oilId,
        every: 10000,
        createdAt: DateTime.utc(2026),
      ),
    ),
  ).id;

  /// Makes the test vehicle's odometer 12,000 km: oil 2,000 km overdue.
  Future<void> drive() async => okValue(
    await fixture.refuels.add(
      testRefuel(vehicleId: vehicleId, odometer: 12000),
    ),
  );

  setUp(() async {
    fixture = OdometerFixture();
    types = VehicleServiceTypeRepositoryLocal(database: fixture.db);
    reminders = VehicleServiceReminderRepositoryLocal(database: fixture.db);
    service = FakeNotificationService()..permissionGranted = true;
    settings = FakeSettingsRepository(
      const AppSettings(locale: 'it', notificationsEnabled: true),
    );
    today = toEpochDay(DateTime.utc(2026, 12, 29));
    vehicleId = okValue(await fixture.vehicles.add(testVehicle())).id;
    oilId = okValue(
      await types.add(
        const VehicleServiceType(id: '', icon: 'mdi-oil', label: 'Olio'),
      ),
    ).id;
  });

  tearDown(() => fixture.db.close());

  test('schedules the overdue reminders once started', () async {
    final reminderId = await addKmReminder();
    await drive();
    final scheduler = build();
    await pumpEventQueue();
    expect(service.pending, isEmpty, reason: 'nothing before start');

    scheduler.start();
    await pumpEventQueue();

    expect(service.initializations.map((i) => i.name), ['Promemoria scaduti']);
    final notification = service.pending[notificationIdFor(reminderId)]!;
    expect(notification.title, 'Olio scaduto');
    expect(notification.body, 'Fiat 500 AA000AA: superato di 2.000 km');
    expect(notification.firstSlotLocal, DateTime(2026, 12, 29, 10));
  });

  test('follows the data: a new service cancels the notification', () async {
    final reminderId = await addKmReminder();
    build().start();
    await pumpEventQueue();
    expect(service.pending, isEmpty, reason: 'not overdue yet');

    await drive();
    await pumpEventQueue();
    expect(service.pending.keys, [notificationIdFor(reminderId)]);

    okValue(
      await fixture.services.add(
        testService(
          vehicleId: vehicleId,
          odometer: 12000,
        ).copyWith(vehicleServiceTypeId: oilId),
      ),
    );
    await pumpEventQueue();
    expect(service.pending, isEmpty);
    expect(service.cancelled, [notificationIdFor(reminderId)]);
    expect(service.cancelAllCount, 0);
  });

  test('follows the locale', () async {
    final reminderId = await addKmReminder();
    await drive();
    build().start();
    await pumpEventQueue();

    okValue(await settings.setLocale('en'));
    await pumpEventQueue();

    expect(
      service.pending[notificationIdFor(reminderId)]!.title,
      'Olio overdue',
    );
  });

  test('disabled: cancels everything and schedules nothing', () async {
    await addKmReminder();
    await drive();
    settings = FakeSettingsRepository(const AppSettings(locale: 'it'));
    build().start();
    await pumpEventQueue();

    expect(service.pending, isEmpty);
    expect(service.cancelAllCount, 1);
  });

  group('setEnabled', () {
    setUp(() {
      settings = FakeSettingsRepository(const AppSettings(locale: 'it'));
      service.permissionGranted = false;
    });

    test(
      'true asks the permission and, granted, stores and schedules',
      () async {
        final reminderId = await addKmReminder();
        await drive();
        final scheduler = build()..start();
        await pumpEventQueue();

        expect(okValue(await scheduler.setEnabled(true)), isTrue);
        await pumpEventQueue();

        expect(service.permissionRequests, 1);
        expect(settings.current.notificationsEnabled, isTrue);
        expect(service.pending.keys, [notificationIdFor(reminderId)]);
      },
    );

    test('true, denied: stores nothing and returns false', () async {
      service.grantOnRequest = false;
      final scheduler = build()..start();

      expect(okValue(await scheduler.setEnabled(true)), isFalse);

      expect(settings.current.notificationsEnabled, isFalse);
      expect(settings.writes, isEmpty);
    });

    test('false stores false and cancels everything', () async {
      settings = FakeSettingsRepository(
        const AppSettings(locale: 'it', notificationsEnabled: true),
      );
      service.permissionGranted = true;
      await addKmReminder();
      await drive();
      final scheduler = build()..start();
      await pumpEventQueue();
      expect(service.pending, isNotEmpty);

      expect(okValue(await scheduler.setEnabled(false)), isFalse);
      await pumpEventQueue();

      expect(settings.current.notificationsEnabled, isFalse);
      expect(service.pending, isEmpty);
    });

    test('a failed write is returned as an error', () async {
      settings.writeError = Exception('disk full');
      final scheduler = build()..start();

      expect(await scheduler.setEnabled(true), isA<Error<bool>>());
    });
  });

  group('checkPermissionOnResume', () {
    test('a revoked permission turns notifications off', () async {
      await addKmReminder();
      await drive();
      final scheduler = build()..start();
      await pumpEventQueue();
      expect(service.pending, isNotEmpty);

      service.permissionGranted = false;
      await scheduler.checkPermissionOnResume();
      await pumpEventQueue();

      expect(settings.current.notificationsEnabled, isFalse);
      expect(service.pending, isEmpty);
    });

    test('a granted permission changes nothing', () async {
      final scheduler = build()..start();
      await pumpEventQueue();

      await scheduler.checkPermissionOnResume();

      expect(settings.writes, isEmpty);
      expect(settings.current.notificationsEnabled, isTrue);
    });
  });

  test('refresh re-reads the day and the time zone', () async {
    // Monthly, created 1 December 2026: due 1 January 2027.
    final reminderId = okValue(
      await reminders.add(
        VehicleServiceReminder(
          id: '',
          vehicleId: vehicleId,
          vehicleServiceTypeId: oilId,
          interval: const ReminderInterval(value: 1, unit: IntervalUnit.months),
          createdAt: DateTime.utc(2026, 12),
        ),
      ),
    ).id;
    final scheduler = build()..start();
    await pumpEventQueue();
    expect(
      service.pending[notificationIdFor(reminderId)]!.body,
      'Fiat 500 AA000AA: scaduto il 01/01/2027',
    );
    expect(service.initializations, hasLength(1));
    expect(
      service.pending[notificationIdFor(reminderId)]!.firstSlotLocal,
      DateTime(2027, 1, 1, 10),
    );

    today = toEpochDay(DateTime.utc(2027, 1, 2));
    scheduler.refresh();
    await pumpEventQueue();

    expect(service.initializations, hasLength(2));
    expect(
      service.pending[notificationIdFor(reminderId)]!.firstSlotLocal,
      DateTime(2027, 1, 2, 10),
      reason: 'overdue on the new day, so from its next slot',
    );
  });

  test('an unsupported platform does nothing', () async {
    service = FakeNotificationService(isSupported: false);
    await addKmReminder();
    await drive();
    final scheduler = build()..start();
    await pumpEventQueue();

    expect(scheduler.isSupported, isFalse);
    expect(okValue(await scheduler.setEnabled(true)), isFalse);
    scheduler.refresh();
    await scheduler.checkPermissionOnResume();
    await pumpEventQueue();

    expect(service.pending, isEmpty);
    expect(service.initializations, isEmpty);
    expect(service.cancelAllCount, 0);
    expect(service.permissionRequests, 0);
  });
}
