import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/odometer_reading.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/domain/reports/odometer_readings.dart';

import 'report_fixtures.dart';

void main() {
  group('odometerReadings', () {
    test('collects refuels, services and the purchase, sorted', () {
      final readings = odometerReadings(vehicleC, refuelsC, servicesC);
      expect(readings.map((r) => r.odometer), [
        8000,
        10000,
        10800,
        11200,
        11500,
        11900,
      ]);
      expect(readings.first.source, OdometerReadingSource.purchase);
    });

    test('skips records without odometer and of other vehicles', () {
      final readings = odometerReadings(vehicleE, [
        refuelE,
        refuel('x', 'C', (2026, 1, 1), odometer: 5),
      ], []);
      expect(readings, isEmpty);
    });

    test('ignores the purchase unless both date and odometer are set', () {
      final onlyDate = vehicle('X', purchase: (2025, 1, 1));
      final onlyOdometer = vehicle('Y', purchaseOdometer: 100);
      expect(odometerReadings(onlyDate, [], []), isEmpty);
      expect(odometerReadings(onlyOdometer, [], []), isEmpty);
    });
  });

  group('kmDriven (F3)', () {
    test('vehicle C, January: from the last reading before P', () {
      final km = kmDriven(
        odometerReadings(vehicleC, refuelsC, servicesC),
        january,
      ).dataOrNull!;
      expect(km.km, 1500);
      expect(km.start.odometer, 10000);
      expect(km.start.date, day(2025, 12, 28));
      expect(km.end.odometer, 11500);
      expect(km.end.date, day(2026, 1, 28));
      expect(km.kmPerMonth, closeTo(1472.78, 0.005));
    });

    test('vehicle C, all time: from the purchase to the latest reading', () {
      final km = kmDriven(
        odometerReadings(vehicleC, refuelsC, servicesC),
        allTime,
      ).dataOrNull!;
      expect(km.km, 3900);
      expect(km.start.source, OdometerReadingSource.purchase);
    });

    test('vehicle C, 10-15 January: no reading in P', () {
      expect(
        kmDriven(
          odometerReadings(vehicleC, refuelsC, servicesC),
          period((2026, 1, 10), (2026, 1, 15)),
        ),
        const SectionInsufficient<KmDriven>(
          InsufficientReason.noReadingInPeriod,
        ),
      );
    });

    test('vehicle D, January: no reading before P, start = purchase', () {
      final km = kmDriven(
        odometerReadings(vehicleD, [refuelD], []),
        january,
      ).dataOrNull!;
      expect(km.km, 400);
    });

    test('vehicle D without the refuel: single reading', () {
      expect(
        kmDriven(odometerReadings(vehicleD, [], []), january),
        const SectionInsufficient<KmDriven>(InsufficientReason.singleReading),
      );
    });

    test('vehicle E: refuel without odometer gives no reading', () {
      expect(
        kmDriven(odometerReadings(vehicleE, [refuelE], []), january),
        const SectionInsufficient<KmDriven>(
          InsufficientReason.noReadingInPeriod,
        ),
      );
    });
  });

  group('kmDriven edge cases', () {
    test('a lower end reading is inconsistent', () {
      final readings = odometerReadings(vehicle('X'), [
        refuel('a', 'X', (2025, 12, 1), odometer: 5000),
        refuel('b', 'X', (2026, 1, 10), odometer: 4000),
      ], []);
      expect(
        kmDriven(readings, january),
        const SectionInsufficient<KmDriven>(
          InsufficientReason.inconsistentOdometer,
        ),
      );
    });

    test('equal start and end dates leave km per month undefined', () {
      final readings = odometerReadings(vehicle('X'), [
        refuel('a', 'X', (2026, 1, 10), odometer: 5000),
        refuel('b', 'X', (2026, 1, 10), odometer: 5100),
      ], []);
      final km = kmDriven(readings, january).dataOrNull!;
      expect(km.km, 100);
      expect(km.kmPerMonth, isNull);
    });

    test('same-day readings are ordered by odometer, then id', () {
      final readings = odometerReadings(vehicle('X'), [
        refuel('z', 'X', (2026, 1, 10), odometer: 5100),
        refuel('a', 'X', (2026, 1, 10), odometer: 5000),
      ], []);
      expect(readings.map((r) => r.sourceId), ['a', 'z']);
    });
  });
}
