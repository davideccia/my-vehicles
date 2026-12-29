// Port of the Kotlin VehicleServiceReminderRepositoryTest, plus paging.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_reminder_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';

import 'result_helpers.dart';

VehicleServiceReminder _reminder({String vehicleId = 'v1'}) =>
    VehicleServiceReminder(
      id: '',
      vehicleId: vehicleId,
      vehicleServiceTypeId: 'st1',
      every: 10000,
      createdAt: DateTime.utc(2026, 12, 1),
    );

void main() {
  late AppDatabase db;
  late VehicleServiceReminderRepositoryLocal repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = VehicleServiceReminderRepositoryLocal(database: db);
  });

  tearDown(() => db.close());

  Future<List<VehicleServiceReminder>> all() =>
      repo.watchPage(limit: 100).first;

  group('VehicleServiceReminderRepository (Kotlin port)', () {
    test('create inserts a reminder', () async {
      okValue(await repo.add(_reminder()));

      expect(await all(), hasLength(1));
    });

    test('read returns the inserted reminder for its vehicle', () async {
      final added = okValue(await repo.add(_reminder()));

      expect(await repo.watchPage(vehicleId: 'v1', limit: 7).first, [added]);
    });

    test('update changes the reminder', () async {
      final added = okValue(await repo.add(_reminder()));

      okValue(await repo.update(added.copyWith(every: 15000)));

      expect((await all()).single.every, 15000);
    });

    test('delete removes the reminder', () async {
      final added = okValue(await repo.add(_reminder()));

      okValue(await repo.delete(added.id));

      expect(await all(), isEmpty);
    });
  });

  group('cadences', () {
    final cases = {
      'km only': _reminder(),
      'time only': _reminder().copyWith(
        every: null,
        interval: const ReminderInterval(value: 2, unit: IntervalUnit.years),
      ),
      'km and time': _reminder().copyWith(
        every: 15000,
        interval: const ReminderInterval(value: 1, unit: IntervalUnit.years),
      ),
    };
    for (final MapEntry(key: name, value: reminder) in cases.entries) {
      test('$name round-trips through add and watchPage', () async {
        final added = okValue(await repo.add(reminder));

        expect(added, reminder.copyWith(id: added.id));
        expect(await all(), [added]);
      });
    }

    test('update can switch a km reminder to time only', () async {
      final added = okValue(await repo.add(_reminder()));
      final timeOnly = added.copyWith(
        every: null,
        interval: const ReminderInterval(value: 30, unit: IntervalUnit.days),
      );

      okValue(await repo.update(timeOnly));

      expect(await all(), [timeOnly]);
    });
  });

  test('update keeps the stored createdAt', () async {
    final added = okValue(await repo.add(_reminder()));

    okValue(
      await repo.update(
        added.copyWith(every: 15000, createdAt: DateTime.utc(2030)),
      ),
    );

    expect(await all(), [added.copyWith(every: 15000)]);
  });

  test('add stores the reminder under a new id, ignoring its own', () async {
    final added = okValue(await repo.add(_reminder().copyWith(id: 'mine')));

    expect(added.id, isNot(anyOf('', 'mine')));
    expect((await all()).single, added);
  });

  test('watchPage filters by vehicle and stops at limit', () async {
    okValue(await repo.add(_reminder()));
    okValue(await repo.add(_reminder()));
    okValue(await repo.add(_reminder()));
    okValue(await repo.add(_reminder(vehicleId: 'v2')));

    expect(await repo.watchPage(vehicleId: 'v1', limit: 2).first, hasLength(2));
    expect(await repo.watchPage(vehicleId: 'v2', limit: 7).first, hasLength(1));
    expect(await repo.watchPage(limit: 7).first, hasLength(4));
  });

  test('watchAll emits every reminder of every vehicle, live', () async {
    final emissions = expectLater(
      repo.watchAll(),
      emitsInOrder([isEmpty, emitsThrough(hasLength(2))]),
    );
    await pumpEventQueue();

    final first = okValue(await repo.add(_reminder()));
    final second = okValue(await repo.add(_reminder(vehicleId: 'v2')));

    await emissions;
    expect(await repo.watchAll().first, unorderedEquals([first, second]));
  });
}
