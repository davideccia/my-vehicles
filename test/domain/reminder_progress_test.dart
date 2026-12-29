import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/service_type_last_service.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_max_odometer.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/reminder_progress.dart';

/// The epoch day of [year]-[month]-[day].
int day(int year, int month, int day) =>
    toEpochDay(DateTime.utc(year, month, day));

VehicleServiceReminder reminder({
  String id = 'r1',
  String vehicleId = 'v1',
  String typeId = 't1',
  int? every = 10000,
  ReminderInterval? interval,
  DateTime? createdAt,
}) => VehicleServiceReminder(
  id: id,
  vehicleId: vehicleId,
  vehicleServiceTypeId: typeId,
  every: every,
  interval: interval,
  createdAt: createdAt ?? DateTime.utc(2026, 3, 1),
);

ServiceTypeLastService last(
  String vehicleId,
  String typeId,
  int odometer, [
  DateTime? date,
]) => ServiceTypeLastService(
  vehicleId: vehicleId,
  vehicleServiceTypeId: typeId,
  lastOdometer: odometer,
  lastDate: date,
);

VehicleMaxOdometer max(String vehicleId, int odometer) =>
    VehicleMaxOdometer(vehicleId: vehicleId, maxOdometer: odometer);

Vehicle vehicle(String id, {DateTime? purchaseDate}) => Vehicle(
  id: id,
  plateNumber: 'PLATE-$id',
  brand: 'Fiat',
  model: 'Panda',
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
  purchaseDate: purchaseDate,
);

const yearly = ReminderInterval(value: 1, unit: IntervalUnit.years);

void main() {
  group('TimeProgress.compute', () {
    test('every 100 days, 50 days in: halfway, due 100 days later', () {
      final p = TimeProgress.compute(
        anchorDate: DateTime.utc(2026, 1, 1),
        interval: const ReminderInterval(value: 100, unit: IntervalUnit.days),
        today: day(2026, 2, 20),
      );
      expect(p.dueDate, DateTime.utc(2026, 4, 11));
      expect(p.isOverdue, isFalse);
      expect(p.progress, 0.5);
      expect(p.daysLeft, 50);
      expect(p.overdueByDays, 0);
      expect(p.status, ReminderStatus.ok);
    });

    DateTime due(DateTime anchor, int value, IntervalUnit unit) =>
        TimeProgress.compute(
          anchorDate: anchor,
          interval: ReminderInterval(value: value, unit: unit),
          today: day(2020, 1, 1),
        ).dueDate;

    test('months move on the calendar', () {
      expect(
        due(DateTime.utc(2026, 3, 15), 2, IntervalUnit.months),
        DateTime.utc(2026, 5, 15),
      );
      expect(
        due(DateTime.utc(2026, 11, 10), 3, IntervalUnit.months),
        DateTime.utc(2027, 2, 10),
      );
      expect(
        due(DateTime.utc(2026, 1, 31), 120, IntervalUnit.months),
        DateTime.utc(2036, 1, 31),
      );
    });

    test('a month past a shorter month ends on its last day', () {
      expect(
        due(DateTime.utc(2027, 1, 31), 1, IntervalUnit.months),
        DateTime.utc(2027, 2, 28),
      );
      expect(
        due(DateTime.utc(2028, 1, 31), 1, IntervalUnit.months),
        DateTime.utc(2028, 2, 29),
      );
      expect(
        due(DateTime.utc(2026, 8, 31), 1, IntervalUnit.months),
        DateTime.utc(2026, 9, 30),
      );
    });

    test('years move on the calendar; 29 February lands on 28', () {
      expect(
        due(DateTime.utc(2026, 6, 12), 2, IntervalUnit.years),
        DateTime.utc(2028, 6, 12),
      );
      expect(
        due(DateTime.utc(2028, 2, 29), 1, IntervalUnit.years),
        DateTime.utc(2029, 2, 28),
      );
      expect(
        due(DateTime.utc(2028, 2, 29), 4, IntervalUnit.years),
        DateTime.utc(2032, 2, 29),
      );
    });

    test('days cross a leap February', () {
      expect(
        due(DateTime.utc(2028, 2, 28), 2, IntervalUnit.days),
        DateTime.utc(2028, 3, 1),
      );
    });

    // Every 100 days from 2026-01-01: due 2026-04-11.
    TimeProgress hundredDays(int today) => TimeProgress.compute(
      anchorDate: DateTime.utc(2026, 1, 1),
      interval: const ReminderInterval(value: 100, unit: IntervalUnit.days),
      today: today,
    );

    test('the due date itself is overdue by 0 days', () {
      final p = hundredDays(day(2026, 4, 11));
      expect(p.isOverdue, isTrue);
      expect(p.overdueByDays, 0);
      expect(p.daysLeft, 0);
      expect(p.progress, 1.0);
      expect(p.status, ReminderStatus.overdue);
    });

    test('the day before the due date: 1 day left, due soon', () {
      final p = hundredDays(day(2026, 4, 10));
      expect(p.isOverdue, isFalse);
      expect(p.daysLeft, 1);
      expect(p.progress, 0.99);
      expect(p.status, ReminderStatus.dueSoon);
    });

    test('past the due date: overdue by the days since, clamped', () {
      final p = hundredDays(day(2026, 5, 1));
      expect(p.overdueByDays, 20);
      expect(p.progress, 1.0);
    });

    test('due soon from 90% of the interval', () {
      expect(hundredDays(day(2026, 3, 31)).status, ReminderStatus.ok);
      expect(hundredDays(day(2026, 4, 1)).progress, 0.9);
      expect(hundredDays(day(2026, 4, 1)).status, ReminderStatus.dueSoon);
    });

    test('before the anchor: progress 0, every day of the gap left', () {
      final p = hundredDays(day(2025, 12, 22));
      expect(p.progress, 0.0);
      expect(p.daysLeft, 110);
      expect(p.status, ReminderStatus.ok);
    });

    test('a month from 31 January lasts 28 days in 2027', () {
      final p = TimeProgress.compute(
        anchorDate: DateTime.utc(2027, 1, 31),
        interval: const ReminderInterval(value: 1, unit: IntervalUnit.months),
        today: day(2027, 2, 14),
      );
      expect(p.dueDate, DateTime.utc(2027, 2, 28));
      expect(p.progress, 0.5);
      expect(p.daysLeft, 14);
    });
  });

  group('KmProgress.compute', () {
    KmProgress compute(int current) => KmProgress.compute(
      currentOdometer: current,
      lastServiceOdometer: 20000,
      every: 10000,
    );

    test('halfway: not overdue, progress 0.5, 5000 km remaining', () {
      final p = compute(25000);
      expect(p.recommendedOdometer, 30000);
      expect(p.isOverdue, isFalse);
      expect(p.progress, 0.5);
      expect(p.remainingKm, 5000);
      expect(p.overdueByKm, 0);
      expect(p.status, ReminderStatus.ok);
    });

    test('exactly at the recommended odometer is overdue by 0', () {
      final p = compute(30000);
      expect(p.isOverdue, isTrue);
      expect(p.overdueByKm, 0);
      expect(p.remainingKm, 0);
      expect(p.progress, 1.0);
      expect(p.status, ReminderStatus.overdue);
    });

    test('past the recommended odometer: overdue by the excess, clamped', () {
      final p = compute(31000);
      expect(p.isOverdue, isTrue);
      expect(p.overdueByKm, 1000);
      expect(p.progress, 1.0);
    });

    test('current below the last service clamps progress to 0', () {
      final p = compute(15000);
      expect(p.progress, 0.0);
      expect(p.isOverdue, isFalse);
      expect(p.remainingKm, 15000);
    });

    test('due soon from 90% of the interval', () {
      expect(compute(28999).status, ReminderStatus.ok);
      expect(compute(29000).status, ReminderStatus.dueSoon);
      expect(compute(29999).status, ReminderStatus.dueSoon);
    });

    test('every = 0 gives progress 1 and overdue when current >= last', () {
      final p = KmProgress.compute(
        currentOdometer: 20000,
        lastServiceOdometer: 20000,
        every: 0,
      );
      expect(p.progress, 1.0);
      expect(p.isOverdue, isTrue);
    });
  });

  group('ReminderTracker', () {
    ReminderTracker tracker({
      List<VehicleMaxOdometer> refuels = const [],
      List<VehicleMaxOdometer> services = const [],
      List<ServiceTypeLastService> lastServices = const [],
      List<Vehicle> vehicles = const [],
      int? today,
    }) => ReminderTracker(
      maxRefuelOdometers: refuels,
      maxServiceOdometers: services,
      lastServices: lastServices,
      vehicles: vehicles,
      today: today ?? day(2026, 12, 29),
    );

    test('current odometer is the max of refuel and service maxima', () {
      final t = tracker(
        refuels: [max('v1', 25000)],
        services: [max('v1', 22000)],
        lastServices: [last('v1', 't1', 20000)],
      );
      final km = t.progressFor(reminder()).km!;
      expect(km.currentOdometer, 25000);
      expect(km.lastServiceOdometer, 20000);
      expect(km.progress, 0.5);

      final serviceAhead = tracker(
        refuels: [max('v1', 21000)],
        services: [max('v1', 26000)],
      );
      expect(serviceAhead.currentOdometerFor('v1'), 26000);
    });

    test('a vehicle with no refuels or services has current 0', () {
      final t = tracker(refuels: [max('other', 90000)]);
      expect(t.currentOdometerFor('v1'), 0);
      expect(t.progressFor(reminder()).km!.progress, 0.0);
    });

    test('no service of the type: km count from 0', () {
      final t = tracker(refuels: [max('v1', 4000)]);
      final km = t.progressFor(reminder()).km!;
      expect(km.lastServiceOdometer, 0);
      expect(km.recommendedOdometer, 10000);
      expect(km.progress, 0.4);
    });

    test('last-service lookup is keyed by vehicle and service type', () {
      final t = tracker(
        refuels: [max('v1', 30000), max('v2', 30000)],
        lastServices: [
          last('v1', 't1', 20000),
          last('v1', 't2', 5000),
          last('v2', 't1', 28000),
        ],
      );
      expect(t.lastServiceFor(reminder())?.lastOdometer, 20000);
      expect(t.lastServiceFor(reminder(typeId: 't2'))?.lastOdometer, 5000);
      expect(t.lastServiceFor(reminder(vehicleId: 'v2'))?.lastOdometer, 28000);
      expect(t.lastServiceFor(reminder(typeId: 't3')), isNull);
      expect(t.progressFor(reminder(vehicleId: 'v2')).progress, 0.2);
    });

    test('km only: no time progress, the overall is the km one', () {
      final p = tracker(
        refuels: [max('v1', 29500)],
        lastServices: [last('v1', 't1', 20000, DateTime.utc(2020, 1, 1))],
      ).progressFor(reminder());
      expect(p.time, isNull);
      expect(p.km!.remainingKm, 500);
      expect(p.thresholds, [p.km]);
      expect(p.progress, 0.95);
      expect(p.status, ReminderStatus.dueSoon);
      expect(p.isOverdue, isFalse);
    });

    test('time only: anchored on the last service date', () {
      final p = tracker(
        refuels: [max('v1', 99000)],
        lastServices: [last('v1', 't1', 20000, DateTime.utc(2026, 3, 10))],
        vehicles: [vehicle('v1', purchaseDate: DateTime.utc(2024, 1, 1))],
        today: day(2026, 12, 29),
      ).progressFor(reminder(every: null, interval: yearly));
      expect(p.km, isNull);
      expect(p.thresholds, [p.time]);
      final time = p.time!;
      expect(time.anchorDate, DateTime.utc(2026, 3, 10));
      expect(time.dueDate, DateTime.utc(2027, 3, 10));
      expect(time.daysLeft, 71);
      expect(p.status, ReminderStatus.ok);
    });

    test('no service: time anchored on the purchase date', () {
      final p = tracker(
        vehicles: [vehicle('v1', purchaseDate: DateTime.utc(2025, 12, 1))],
        today: day(2026, 12, 29),
      ).progressFor(reminder(every: null, interval: yearly));
      expect(p.time!.anchorDate, DateTime.utc(2025, 12, 1));
      expect(p.time!.dueDate, DateTime.utc(2026, 12, 1));
      expect(p.time!.overdueByDays, 28);
      expect(p.status, ReminderStatus.overdue);
      expect(p.isOverdue, isTrue);
    });

    test('no service, no purchase date: anchored on the creation day', () {
      final p = tracker(vehicles: [vehicle('v1')], today: day(2026, 12, 29))
          .progressFor(
            reminder(
              every: null,
              interval: const ReminderInterval(
                value: 6,
                unit: IntervalUnit.months,
              ),
              createdAt: DateTime.utc(2026, 8, 31),
            ),
          );
      expect(p.time!.anchorDate, DateTime.utc(2026, 8, 31));
      expect(p.time!.dueDate, DateTime.utc(2027, 2, 28));
      expect(p.time!.daysLeft, 61);
    });

    test('a last service without a date falls back to the purchase date', () {
      final p = tracker(
        lastServices: [last('v1', 't1', 20000)],
        vehicles: [vehicle('v1', purchaseDate: DateTime.utc(2026, 6, 1))],
      ).progressFor(reminder(every: null, interval: yearly));
      expect(p.time!.anchorDate, DateTime.utc(2026, 6, 1));
    });

    test('km and time: overdue by time while km is on track', () {
      final p = tracker(
        refuels: [max('v1', 25000)],
        lastServices: [last('v1', 't1', 20000, DateTime.utc(2025, 12, 1))],
        today: day(2026, 12, 29),
      ).progressFor(reminder(interval: yearly));
      expect(p.thresholds, [p.km, p.time]);
      expect(p.km!.status, ReminderStatus.ok);
      expect(p.time!.status, ReminderStatus.overdue);
      expect(p.status, ReminderStatus.overdue);
      expect(p.isOverdue, isTrue);
      expect(p.progress, 1.0);
    });

    test('km and time: the worse status and the higher progress win', () {
      // Km: 9 200 of 10 000 = 92%, due soon. Time: from 2026-07-01, a year
      // until 2027-07-01; 181 of 365 days = 49.6%, ok.
      final p = tracker(
        refuels: [max('v1', 29200)],
        lastServices: [last('v1', 't1', 20000, DateTime.utc(2026, 7, 1))],
        today: day(2026, 12, 29),
      ).progressFor(reminder(interval: yearly));
      expect(p.km!.status, ReminderStatus.dueSoon);
      expect(p.time!.status, ReminderStatus.ok);
      expect(p.time!.daysLeft, 184);
      expect(p.status, ReminderStatus.dueSoon);
      expect(p.progress, 0.92);
    });

    test('anyOverdue is true when at least one reminder is overdue', () {
      final t = tracker(
        refuels: [max('v1', 30000)],
        lastServices: [
          last('v1', 't1', 20000, DateTime.utc(2026, 12, 1)),
          last('v1', 't2', 25000, DateTime.utc(2025, 1, 1)),
        ],
      );
      final onTrack = reminder(id: 'a', typeId: 't2');
      final dueByKm = reminder(id: 'b');
      final dueByTime = reminder(id: 'c', typeId: 't2', interval: yearly);
      expect(t.anyOverdue([onTrack]), isFalse);
      expect(t.anyOverdue([onTrack, dueByKm]), isTrue);
      expect(t.anyOverdue([onTrack, dueByTime]), isTrue);
      expect(t.anyOverdue(const []), isFalse);
    });

    test('exposes the day it computes for', () {
      expect(tracker(today: day(2027, 1, 1)).today, day(2027, 1, 1));
    });
  });
}
