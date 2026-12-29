import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/service_type_last_service.dart';
import 'package:my_vehicles/domain/models/vehicle_max_odometer.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/reminder_progress.dart';

VehicleServiceReminder reminder({
  String id = 'r1',
  String vehicleId = 'v1',
  String typeId = 't1',
  int every = 10000,
}) => VehicleServiceReminder(
  id: id,
  vehicleId: vehicleId,
  vehicleServiceTypeId: typeId,
  every: every,
);

ServiceTypeLastService last(String vehicleId, String typeId, int odometer) =>
    ServiceTypeLastService(
      vehicleId: vehicleId,
      vehicleServiceTypeId: typeId,
      lastOdometer: odometer,
    );

VehicleMaxOdometer max(String vehicleId, int odometer) =>
    VehicleMaxOdometer(vehicleId: vehicleId, maxOdometer: odometer);

void main() {
  group('ReminderProgress.compute', () {
    ReminderProgress compute(int current) => ReminderProgress.compute(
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
    });

    test('exactly at the recommended odometer is overdue by 0', () {
      final p = compute(30000);
      expect(p.isOverdue, isTrue);
      expect(p.overdueByKm, 0);
      expect(p.remainingKm, 0);
      expect(p.progress, 1.0);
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

    test('every = 0 gives progress 1 and overdue when current >= last', () {
      final p = ReminderProgress.compute(
        currentOdometer: 20000,
        lastServiceOdometer: 20000,
        every: 0,
      );
      expect(p.progress, 1.0);
      expect(p.isOverdue, isTrue);
    });

    test('negative every also gives progress 1', () {
      final p = ReminderProgress.compute(
        currentOdometer: 0,
        lastServiceOdometer: 20000,
        every: -5,
      );
      expect(p.progress, 1.0);
      expect(p.isOverdue, isFalse);
    });
  });

  group('ReminderOdometers', () {
    test('current odometer is the max of refuel and service maxima', () {
      final odometers = ReminderOdometers(
        maxRefuelOdometers: [max('v1', 25000)],
        maxServiceOdometers: [max('v1', 22000)],
        lastServices: [last('v1', 't1', 20000)],
      );
      final p = odometers.progressFor(reminder());
      expect(p.currentOdometer, 25000);
      expect(p.lastServiceOdometer, 20000);
      expect(p.progress, 0.5);

      final serviceAhead = ReminderOdometers(
        maxRefuelOdometers: [max('v1', 21000)],
        maxServiceOdometers: [max('v1', 26000)],
        lastServices: const [],
      );
      expect(serviceAhead.currentOdometerFor('v1'), 26000);
    });

    test('no service of the type: last is 0, recommended is every', () {
      final odometers = ReminderOdometers(
        maxRefuelOdometers: [max('v1', 4000)],
        maxServiceOdometers: const [],
        lastServices: const [],
      );
      final p = odometers.progressFor(reminder());
      expect(p.lastServiceOdometer, 0);
      expect(p.recommendedOdometer, 10000);
      expect(p.progress, 0.4);
    });

    test('a vehicle with no refuels or services has current 0', () {
      final odometers = ReminderOdometers(
        maxRefuelOdometers: [max('other', 90000)],
        maxServiceOdometers: [max('other', 90000)],
        lastServices: const [],
      );
      final p = odometers.progressFor(reminder());
      expect(p.currentOdometer, 0);
      expect(p.isOverdue, isFalse);
      expect(p.progress, 0.0);
    });

    test('the purchase odometer is not part of the current odometer', () {
      // ReminderOdometers takes no vehicle at all: only refuel and service
      // maxima count, as in the Kotlin app.
      final odometers = ReminderOdometers(
        maxRefuelOdometers: const [],
        maxServiceOdometers: const [],
        lastServices: const [],
      );
      expect(odometers.currentOdometerFor('v1'), 0);
    });

    test('last-service lookup is keyed by vehicle and service type', () {
      final odometers = ReminderOdometers(
        maxRefuelOdometers: [max('v1', 30000), max('v2', 30000)],
        maxServiceOdometers: const [],
        lastServices: [
          last('v1', 't1', 20000),
          last('v1', 't2', 5000),
          last('v2', 't1', 28000),
        ],
      );
      expect(odometers.lastServiceFor(reminder())?.lastOdometer, 20000);
      expect(
        odometers.lastServiceFor(reminder(typeId: 't2'))?.lastOdometer,
        5000,
      );
      expect(
        odometers.lastServiceFor(reminder(vehicleId: 'v2'))?.lastOdometer,
        28000,
      );
      expect(odometers.lastServiceFor(reminder(typeId: 't3')), isNull);
      expect(odometers.progressFor(reminder(vehicleId: 'v2')).progress, 0.2);
    });

    test('anyOverdue is true when at least one reminder is overdue', () {
      final odometers = ReminderOdometers(
        maxRefuelOdometers: [max('v1', 30000)],
        maxServiceOdometers: const [],
        lastServices: [last('v1', 't1', 20000), last('v1', 't2', 25000)],
      );
      final onTrack = reminder(id: 'a', typeId: 't2');
      final due = reminder(id: 'b');
      expect(odometers.anyOverdue([onTrack]), isFalse);
      expect(odometers.anyOverdue([onTrack, due]), isTrue);
      expect(odometers.anyOverdue(const []), isFalse);
    });
  });

  group('ReminderStatus', () {
    ReminderProgress at(int current) => ReminderProgress.compute(
      currentOdometer: current,
      lastServiceOdometer: 0,
      every: 10000,
    );

    test('due soon from 90% of the interval', () {
      expect(ReminderStatus.dueSoonThreshold, 0.9);
      expect(at(8999).status, ReminderStatus.ok);
      expect(at(9000).status, ReminderStatus.dueSoon);
      expect(at(9999).status, ReminderStatus.dueSoon);
    });

    test('overdue wins over due soon', () {
      expect(at(10000).status, ReminderStatus.overdue);
      expect(ReminderStatus.of(at(12000)), ReminderStatus.overdue);
    });
  });
}
