import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/reminder_notification_repository_local.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/reminder_notifications.dart';
import 'package:my_vehicles/routing/routes.dart';

import '../../helpers/fake_notifications.dart';
import 'result_helpers.dart';

/// 29 December 2026, the plan's day in most tests.
final _today = toEpochDay(DateTime.utc(2026, 12, 29));

PlannedReminderNotification _planned({
  int notificationId = 7,
  String vehicleId = 'v1',
  int? overdueByKm = 1200,
  DateTime? dueDate,
  int? firstDay,
}) => PlannedReminderNotification(
  notificationId: notificationId,
  reminderId: 'r$notificationId',
  vehicleId: vehicleId,
  vehicleBrand: 'Fiat',
  vehicleModel: 'Panda',
  vehiclePlate: 'AB123CD',
  serviceTypeName: 'Tagliando',
  overdueByKm: overdueByKm,
  dueDate: dueDate,
  firstDay: firstDay ?? _today,
);

void main() {
  late FakeNotificationService service;
  late DateTime now;

  ReminderNotificationRepositoryLocal repository() =>
      ReminderNotificationRepositoryLocal(
        service: service,
        payloadFor: Routes.serviceRemindersFor,
        clock: () => now,
      );

  setUp(() {
    service = FakeNotificationService();
    now = DateTime(2026, 12, 29, 9);
  });

  test('isSupported follows the service', () {
    expect(repository().isSupported, isTrue);
    service = FakeNotificationService(isSupported: false);
    expect(repository().isSupported, isFalse);
  });

  group('initialize', () {
    test('names the channel in the app language', () async {
      okValue(await repository().initialize(locale: 'it'));
      okValue(await repository().initialize(locale: 'en'));

      expect(service.initializations.map((i) => i.name), [
        'Promemoria scaduti',
        'Overdue reminders',
      ]);
      expect(service.initializations.first.description, isNotEmpty);
    });

    test('falls back to Italian for an empty or unknown locale', () async {
      okValue(await repository().initialize(locale: ''));
      okValue(await repository().initialize(locale: 'de'));

      expect(service.initializations.map((i) => i.name), [
        'Promemoria scaduti',
        'Promemoria scaduti',
      ]);
    });
  });

  group('apply text', () {
    Future<ScheduledNotification> applied(
      PlannedReminderNotification planned,
      String locale,
    ) async {
      okValue(await repository().apply([planned], locale: locale));
      return service.pending[planned.notificationId]!;
    }

    test('km overdue, in Italian with Italian grouping', () async {
      final n = await applied(_planned(), 'it');
      expect(n.title, 'Tagliando scaduto');
      expect(n.body, 'Fiat Panda AB123CD: superato di 1.200 km');
    });

    test('km overdue, in English with English grouping', () async {
      final n = await applied(_planned(), 'en');
      expect(n.title, 'Tagliando overdue');
      expect(n.body, 'Fiat Panda AB123CD: 1,200 km over');
    });

    test('date overdue', () async {
      final planned = _planned(
        overdueByKm: null,
        dueDate: DateTime.utc(2026, 12, 12),
      );
      expect(
        (await applied(planned, 'it')).body,
        'Fiat Panda AB123CD: scaduto il 12/12/2026',
      );
      expect(
        (await applied(planned, 'en')).body,
        'Fiat Panda AB123CD: due on 12/12/2026',
      );
    });

    test('both overdue', () async {
      final planned = _planned(dueDate: DateTime.utc(2026, 12, 12));
      expect(
        (await applied(planned, 'it')).body,
        'Fiat Panda AB123CD: superato di 1.200 km e scaduto il 12/12/2026',
      );
      expect(
        (await applied(planned, 'en')).body,
        'Fiat Panda AB123CD: 1,200 km over and due on 12/12/2026',
      );
    });

    test('the payload opens the reminders of the vehicle', () async {
      final n = await applied(_planned(vehicleId: 'a-b'), 'it');
      expect(n.payload, '/services/reminders?vehicle=a-b');
    });
  });

  group('first slot at 10:00 local', () {
    Future<DateTime> slot(int firstDay) async {
      okValue(
        await repository().apply([_planned(firstDay: firstDay)], locale: 'it'),
      );
      return service.pending[7]!.firstSlotLocal;
    }

    test('today when 10:00 is still ahead', () async {
      now = DateTime(2026, 12, 29, 9, 59);
      expect(await slot(_today), DateTime(2026, 12, 29, 10));
    });

    test('tomorrow at 10:00 sharp or later', () async {
      now = DateTime(2026, 12, 29, 10);
      expect(await slot(_today), DateTime(2026, 12, 30, 10));
      now = DateTime(2026, 12, 29, 18);
      expect(await slot(_today), DateTime(2026, 12, 30, 10));
    });

    test('moves across the month and year end', () async {
      now = DateTime(2026, 12, 31, 12);
      expect(
        await slot(toEpochDay(DateTime.utc(2026, 12, 31))),
        DateTime(2027, 1, 1, 10),
      );
    });

    test('a past day moves to the next slot from now', () async {
      now = DateTime(2026, 12, 29, 11);
      expect(await slot(_today - 3), DateTime(2026, 12, 30, 10));
    });

    test('a future due day keeps its own 10:00', () async {
      expect(
        await slot(toEpochDay(DateTime.utc(2027, 1, 15))),
        DateTime(2027, 1, 15, 10),
      );
    });
  });

  group('apply ids', () {
    test('schedules every planned id', () async {
      okValue(
        await repository().apply([
          _planned(notificationId: 1),
          _planned(notificationId: 2),
        ], locale: 'it'),
      );
      expect(service.pending.keys, unorderedEquals([1, 2]));
    });

    test('cancels the pending ids no longer planned, never all', () async {
      final repo = repository();
      okValue(
        await repo.apply([
          _planned(notificationId: 1),
          _planned(notificationId: 2),
          _planned(notificationId: 3),
        ], locale: 'it'),
      );

      okValue(await repo.apply([_planned(notificationId: 2)], locale: 'it'));

      expect(service.pending.keys, [2]);
      expect(service.cancelled, unorderedEquals([1, 3]));
      expect(service.cancelAllCount, 0);
    });

    test('an empty plan cancels every pending id', () async {
      final repo = repository();
      okValue(await repo.apply([_planned()], locale: 'it'));
      okValue(await repo.apply(const [], locale: 'it'));
      expect(service.pending, isEmpty);
    });
  });

  test('cancelAll, permissions, taps and launch go to the service', () async {
    final repo = repository();
    okValue(await repo.apply([_planned()], locale: 'it'));
    okValue(await repo.cancelAll());
    expect(service.cancelAllCount, 1);

    expect(okValue(await repo.hasPermission()), isFalse);
    expect(okValue(await repo.requestPermission()), isTrue);
    expect(okValue(await repo.hasPermission()), isTrue);

    service.launch = '/services/reminders?vehicle=v1';
    expect(okValue(await repo.launchPayload()), service.launch);

    final taps = <String>[];
    final subscription = repo.taps.listen(taps.add);
    service.tap('/x');
    await pumpEventQueue();
    await subscription.cancel();
    expect(taps, ['/x']);
  });
}
