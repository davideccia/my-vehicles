import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/service_type_last_service.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_max_odometer.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/domain/reminder_notifications.dart';
import 'package:my_vehicles/domain/reminder_progress.dart';

/// 15 March 2026, the day every plan below is made on.
final int today = toEpochDay(DateTime.utc(2026, 3, 15));

const panda = Vehicle(
  id: 'v1',
  plateNumber: 'AB123CD',
  brand: 'Fiat',
  model: 'Panda',
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
);

const golf = Vehicle(
  id: 'v2',
  plateNumber: 'AA000AA',
  brand: 'Volkswagen',
  model: 'Golf',
  year: 2018,
  fuelType: FuelType.diesel,
  fuelUnit: FuelUnit.liters,
);

const oil = VehicleServiceType(id: 't1', icon: 'mdi-oil', label: 'Tagliando');
const tyres = VehicleServiceType(id: 't2', icon: 'mdi-tire', label: 'Gomme');

const yearly = ReminderInterval(value: 1, unit: IntervalUnit.years);
const everyTwoYears = ReminderInterval(value: 2, unit: IntervalUnit.years);

/// The oil change's yearly due date, 1 March 2026: overdue on [today].
final pastDue = DateTime.utc(2026, 3);

/// The oil change's two-yearly due date, 1 March 2027: after [today].
final futureDue = DateTime.utc(2027, 3);

/// The expected entry for reminder r1 (panda's oil change).
PlannedReminderNotification pandaOil({
  int? overdueByKm,
  DateTime? dueDate,
  required int firstDay,
  bool repeatsDaily = true,
}) => PlannedReminderNotification(
  notificationId: notificationIdFor('r1'),
  reminderId: 'r1',
  vehicleId: 'v1',
  vehicleBrand: 'Fiat',
  vehicleModel: 'Panda',
  vehiclePlate: 'AB123CD',
  serviceTypeName: 'Tagliando',
  overdueByKm: overdueByKm,
  dueDate: dueDate,
  firstDay: firstDay,
  repeatsDaily: repeatsDaily,
);

VehicleServiceReminder reminder({
  String id = 'r1',
  String vehicleId = 'v1',
  String typeId = 't1',
  int? every,
  ReminderInterval? interval,
}) => VehicleServiceReminder(
  id: id,
  vehicleId: vehicleId,
  vehicleServiceTypeId: typeId,
  every: every,
  interval: interval,
  createdAt: DateTime.utc(2025, 3, 1),
);

/// Plans [reminders] on [today] with panda at [odometer] km, golf at 0 km,
/// and the last oil change of panda at 10,000 km on 1 March 2025.
///
/// The next 10:00 slot is on [nextSlotDay], [today] (before 10:00) when
/// omitted.
List<PlannedReminderNotification> plan(
  List<VehicleServiceReminder> reminders, {
  int? nextSlotDay,
  int odometer = 15000,
  List<Vehicle>? vehicles,
  List<VehicleServiceType> serviceTypes = const [oil, tyres],
}) => planReminderNotifications(
  tracker: ReminderTracker(
    maxRefuelOdometers: [
      VehicleMaxOdometer(vehicleId: 'v1', maxOdometer: odometer),
    ],
    maxServiceOdometers: const [],
    lastServices: [
      ServiceTypeLastService(
        vehicleId: 'v1',
        vehicleServiceTypeId: 't1',
        lastOdometer: 10000,
        lastDate: DateTime.utc(2025, 3, 1),
      ),
    ],
    vehicles: vehicles ?? [panda, golf],
    today: today,
  ),
  reminders: reminders,
  vehicles: vehicles ?? [panda, golf],
  serviceTypes: serviceTypes,
  nextSlotDay: nextSlotDay ?? today,
);

void main() {
  group('notificationIdFor', () {
    test('is FNV-1a 32 of the UTF-8 bytes, masked to 31 bits', () {
      // Published FNV-1a 32 test vectors: '' 0x811c9dc5, 'a' 0xe40c292c,
      // 'foobar' 0xbf9cf968.
      expect(notificationIdFor(''), 0x011c9dc5);
      expect(notificationIdFor('a'), 0x640c292c);
      expect(notificationIdFor('foobar'), 0x3f9cf968);
    });

    test('is stable and within the positive 32-bit int range', () {
      const id = '3f2b8c1e-9d4a-4e7b-8f6a-1c2d3e4f5a6b';

      expect(notificationIdFor(id), notificationIdFor(id));
      for (final reminderId in [id, 'é', '0' * 36, 'ffffffff']) {
        expect(notificationIdFor(reminderId), inInclusiveRange(0, 0x7fffffff));
      }
    });

    test('differs for different ids', () {
      expect(
        notificationIdFor('3f2b8c1e-9d4a-4e7b-8f6a-1c2d3e4f5a6b'),
        isNot(notificationIdFor('3f2b8c1e-9d4a-4e7b-8f6a-1c2d3e4f5a6c')),
      );
    });
  });

  group('nextSlotDayAfter', () {
    test('is today before 10:00 local', () {
      expect(
        nextSlotDayAfter(DateTime(2026, 3, 15, 9, 59, 59)),
        toEpochDay(DateTime.utc(2026, 3, 15)),
      );
    });

    test('is tomorrow from 10:00 sharp', () {
      expect(nextSlotDayAfter(DateTime(2026, 3, 15, 10)), today + 1);
      expect(nextSlotDayAfter(DateTime(2026, 3, 15, 23, 59)), today + 1);
    });

    test('moves across the year end', () {
      expect(
        nextSlotDayAfter(DateTime(2026, 12, 31, 12)),
        toEpochDay(DateTime.utc(2027)),
      );
    });
  });

  group('PlannedReminderNotification.slots', () {
    test('a daily one is one slot with the reminder id', () {
      expect(pandaOil(overdueByKm: 0, firstDay: today).slots, [
        (notificationId: notificationIdFor('r1'), day: today),
      ]);
    });

    test('one-shots are the first day and the 6 following, each with its '
        'own id', () {
      final first = toEpochDay(futureDue);
      expect(
        pandaOil(
          dueDate: futureDue,
          firstDay: first,
          repeatsDaily: false,
        ).slots,
        [
          for (var offset = 0; offset < 7; offset++)
            (
              notificationId: notificationIdFor('r1#$offset'),
              day: first + offset,
            ),
        ],
      );
    });
  });

  group('planReminderNotifications', () {
    test('plans a km-overdue reminder from today with the km over', () {
      expect(plan([reminder(every: 4000)]), [
        PlannedReminderNotification(
          notificationId: notificationIdFor('r1'),
          reminderId: 'r1',
          vehicleId: 'v1',
          vehicleBrand: 'Fiat',
          vehicleModel: 'Panda',
          vehiclePlate: 'AB123CD',
          serviceTypeName: 'Tagliando',
          overdueByKm: 1000,
          firstDay: today,
          repeatsDaily: true,
        ),
      ]);
    });

    test('skips a km reminder not yet overdue', () {
      expect(plan([reminder(every: 6000)]), isEmpty);
    });
    test('counts a km threshold reached exactly as overdue by 0 km', () {
      expect(plan([reminder(every: 5000)]), [
        pandaOil(overdueByKm: 0, firstDay: today),
      ]);
    });

    test('plans a time-overdue reminder from today with its due date', () {
      expect(plan([reminder(interval: yearly)]), [
        pandaOil(dueDate: pastDue, firstDay: today),
      ]);
    });

    test('counts the due day itself as overdue', () {
      final days = today - toEpochDay(DateTime.utc(2025, 3));
      final interval = ReminderInterval(value: days, unit: IntervalUnit.days);

      expect(plan([reminder(interval: interval)]), [
        pandaOil(dueDate: fromEpochDay(today), firstDay: today),
      ]);
    });

    test('plans a future time threshold as one-shots from its due day', () {
      expect(plan([reminder(interval: everyTwoYears)]), [
        pandaOil(
          dueDate: futureDue,
          firstDay: toEpochDay(futureDue),
          repeatsDaily: false,
        ),
      ]);
    });

    test('after 10:00 an overdue reminder repeats from tomorrow', () {
      expect(plan([reminder(every: 4000)], nextSlotDay: today + 1), [
        pandaOil(overdueByKm: 1000, firstDay: today + 1),
      ]);
    });

    test('with km overdue and time due on the next slot day, says both', () {
      // Due 16 March 2026, the day after today: overdue at tomorrow's slot.
      final days = today + 1 - toEpochDay(DateTime.utc(2025, 3));
      final interval = ReminderInterval(value: days, unit: IntervalUnit.days);

      expect(
        plan([
          reminder(every: 4000, interval: interval),
        ], nextSlotDay: today + 1),
        [
          pandaOil(
            overdueByKm: 1000,
            dueDate: fromEpochDay(today + 1),
            firstDay: today + 1,
          ),
        ],
      );
    });

    test('a time threshold due tomorrow repeats daily only from a slot '
        'that is the next one', () {
      final days = today + 1 - toEpochDay(DateTime.utc(2025, 3));
      final interval = ReminderInterval(value: days, unit: IntervalUnit.days);
      final dueTomorrow = fromEpochDay(today + 1);

      expect(plan([reminder(interval: interval)]), [
        pandaOil(
          dueDate: dueTomorrow,
          firstDay: today + 1,
          repeatsDaily: false,
        ),
      ], reason: 'before 10:00 the next slot is today, so one-shots');
      expect(plan([reminder(interval: interval)], nextSlotDay: today + 1), [
        pandaOil(dueDate: dueTomorrow, firstDay: today + 1),
      ], reason: 'after 10:00 the next slot is tomorrow, the due day');
    });

    test('with both thresholds overdue, says both', () {
      expect(plan([reminder(every: 4000, interval: yearly)]), [
        pandaOil(overdueByKm: 1000, dueDate: pastDue, firstDay: today),
      ]);
    });

    test('with km overdue and time ahead, starts today with km only', () {
      expect(plan([reminder(every: 4000, interval: everyTwoYears)]), [
        pandaOil(overdueByKm: 1000, firstDay: today),
      ]);
    });

    test('with km not overdue and time ahead, starts on the due day', () {
      expect(plan([reminder(every: 6000, interval: everyTwoYears)]), [
        pandaOil(
          dueDate: futureDue,
          firstDay: toEpochDay(futureDue),
          repeatsDaily: false,
        ),
      ]);
    });

    test('skips reminders whose vehicle or service type is missing', () {
      final reminders = [
        reminder(id: 'no-vehicle', vehicleId: 'gone', every: 1),
        reminder(id: 'no-type', typeId: 'gone', every: 1),
      ];

      expect(plan(reminders), isEmpty);
    });

    test('sorts by first day, then plate, then service type name', () {
      final planned = plan([
        reminder(id: 'panda-oil-2027', interval: everyTwoYears),
        reminder(id: 'panda-oil-km', every: 4000),
        reminder(id: 'panda-tyres-km', typeId: 't2', every: 10000),
        reminder(
          id: 'golf-tyres-time',
          vehicleId: 'v2',
          typeId: 't2',
          interval: yearly,
        ),
      ]);

      expect(
        [for (final p in planned) p.reminderId],
        ['golf-tyres-time', 'panda-tyres-km', 'panda-oil-km', 'panda-oil-2027'],
      );
    });
  });
}
