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
  bool repeatsDaily = true,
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
  repeatsDaily: repeatsDaily,
);

void main() {
  late FakeNotificationService service;

  ReminderNotificationRepositoryLocal repository() =>
      ReminderNotificationRepositoryLocal(
        service: service,
        payloadFor: Routes.serviceRemindersFor,
      );

  setUp(() => service = FakeNotificationService());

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

  group('slots at 10:00 local', () {
    test('a daily one repeats from 10:00 of its first day', () async {
      okValue(await repository().apply([_planned()], locale: 'it'));

      expect(service.pending.keys, [7]);
      expect(service.pending[7]!.daily, isTrue);
      expect(service.pending[7]!.slotLocal, DateTime(2026, 12, 29, 10));
    });

    test('a future due day gets 7 one-shots from its own 10:00 and no '
        'daily repeat', () async {
      final dueDay = toEpochDay(DateTime.utc(2027, 1, 30));
      okValue(
        await repository().apply([
          _planned(
            overdueByKm: null,
            dueDate: DateTime.utc(2027, 1, 30),
            firstDay: dueDay,
            repeatsDaily: false,
          ),
        ], locale: 'it'),
      );

      expect(service.pending.containsKey(7), isFalse);
      expect(service.pending.values.where((n) => n.daily), isEmpty);
      expect(
        [for (final n in service.pending.values) (id: n.id, slot: n.slotLocal)],
        unorderedEquals([
          (id: notificationIdFor('r7#0'), slot: DateTime(2027, 1, 30, 10)),
          (id: notificationIdFor('r7#1'), slot: DateTime(2027, 1, 31, 10)),
          (id: notificationIdFor('r7#2'), slot: DateTime(2027, 2, 1, 10)),
          (id: notificationIdFor('r7#3'), slot: DateTime(2027, 2, 2, 10)),
          (id: notificationIdFor('r7#4'), slot: DateTime(2027, 2, 3, 10)),
          (id: notificationIdFor('r7#5'), slot: DateTime(2027, 2, 4, 10)),
          (id: notificationIdFor('r7#6'), slot: DateTime(2027, 2, 5, 10)),
        ]),
      );
      expect(service.pending.values.map((n) => n.body).toSet(), {
        'Fiat Panda AB123CD: scaduto il 30/01/2027',
      });
    });

    test('once the due day is reached, the one-shots give way to the daily '
        'repeat', () async {
      final repo = repository();
      final dueDay = toEpochDay(DateTime.utc(2027, 1, 30));
      final due = DateTime.utc(2027, 1, 30);
      okValue(
        await repo.apply([
          _planned(
            overdueByKm: null,
            dueDate: due,
            firstDay: dueDay,
            repeatsDaily: false,
          ),
        ], locale: 'it'),
      );

      okValue(
        await repo.apply([
          _planned(overdueByKm: null, dueDate: due, firstDay: dueDay + 1),
        ], locale: 'it'),
      );

      expect(service.pending.keys, [7]);
      expect(service.pending[7]!.daily, isTrue);
      expect(service.cancelled, hasLength(7));
    });

    test('keeps at most maxPending, daily ones first, then one-shots by '
        'date', () async {
      service = FakeNotificationService(maxPending: 11);
      final soon = _today + 3;
      okValue(
        await repository().apply([
          _planned(notificationId: 1),
          _planned(notificationId: 2),
          _planned(
            notificationId: 3,
            overdueByKm: null,
            dueDate: fromEpochDay(soon + 1),
            firstDay: soon + 1,
            repeatsDaily: false,
          ),
          _planned(
            notificationId: 4,
            overdueByKm: null,
            dueDate: fromEpochDay(soon),
            firstDay: soon,
            repeatsDaily: false,
          ),
        ], locale: 'it'),
      );

      expect(
        service.pending.keys,
        unorderedEquals([
          1,
          2,
          // r4 from soon, r3 from soon + 1: the 9 earliest one-shots, up
          // to soon + 4.
          for (var offset = 0; offset < 5; offset++)
            notificationIdFor('r4#$offset'),
          for (var offset = 0; offset < 4; offset++)
            notificationIdFor('r3#$offset'),
        ]),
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
