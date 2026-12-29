import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/domain/reports/consumption.dart';

import 'report_fixtures.dart';

/// F1 (docs/06-reports.md §6), vehicle A; listed out of order on purpose.
final _f1 = [
  refuel('r7', 'A', (2026, 3, 5), odometer: 11600, liters: 5, tankStatus: 100),
  refuel(
    'r1',
    'A',
    (2025, 12, 20),
    odometer: 10000,
    liters: 40,
    tankStatus: 100,
  ),
  refuel('r2', 'A', (2026, 1, 10), odometer: 10300, liters: 20, tankStatus: 50),
  refuel(
    'r3',
    'A',
    (2026, 1, 25),
    odometer: 10700,
    liters: 30,
    tankStatus: 100,
  ),
  refuel('r4', 'A', (2026, 2, 10), odometer: 11000, liters: 25),
  refuel('r5', 'A', (2026, 2, 20), liters: 10, tankStatus: 100),
  refuel('r6', 'A', (2026, 3, 5), odometer: 11600, liters: 35, tankStatus: 100),
];

/// F2, vehicle B: every tank status null.
final _f2 = [
  refuel('b1', 'B', (2026, 1, 5), odometer: 5000, liters: 30),
  refuel('b2', 'B', (2026, 2, 5), odometer: 5450, liters: 30),
  refuel('b3', 'B', (2026, 3, 5), odometer: 5900, liters: 33),
];

final _year2026 = period((2026, 1, 1), (2026, 12, 31));

void main() {
  group('fullToFullSegments (F1)', () {
    test('r1→r3 and r3→r6; r6→r7 (0 km) discarded', () {
      final segments = fullToFullSegments(_f1);
      expect(segments.map((s) => (s.km, s.liters, s.endDate)), [
        (700, 50.0, day(2026, 1, 25)),
        (900, 70.0, day(2026, 3, 5)),
      ]);
      expect(segments[0].kmPerL, closeTo(14.00, 1e-9));
      expect(segments[1].kmPerL, closeTo(12.857, 0.0005));
    });

    test('a discarded segment restarts the chain at its end', () {
      final segments = fullToFullSegments([
        ..._f1,
        refuel(
          'r8',
          'A',
          (2026, 4, 1),
          odometer: 12000,
          liters: 30,
          tankStatus: 100,
        ),
      ]);
      // r7→r8 counts only r8's liters, not r7's.
      expect(segments.last.km, 400);
      expect(segments.last.liters, 30);
    });
  });

  group('consumptionFor (F1)', () {
    test('year 2026: full-to-full, 1600 km / 120 L', () {
      final c = consumptionFor(_f1, _year2026).dataOrNull!;
      expect(c.method, ConsumptionMethod.fullToFull);
      expect(c.km, 1600);
      expect(c.liters, 120);
      expect(c.kmPerL, closeTo(13.333, 0.0005));
      expect(c.lPer100km, closeTo(7.5, 1e-9));
      expect(c.sampleCount, 2);
    });

    test('January: the r1→r3 segment, 14.00 km/L', () {
      final c = consumptionFor(_f1, january).dataOrNull!;
      expect(c.method, ConsumptionMethod.fullToFull);
      expect(c.kmPerL, closeTo(14.00, 1e-9));
      expect(c.lPer100km, closeTo(7.142857, 1e-6));
    });

    test('February: no segment ends there, naive r3→r4 = 12.00 km/L', () {
      final c = consumptionFor(
        _f1,
        period((2026, 2, 1), (2026, 2, 28)),
      ).dataOrNull!;
      expect(c.method, ConsumptionMethod.naive);
      expect(c.km, 300);
      expect(c.liters, 25);
      expect(c.kmPerL, closeTo(12.00, 1e-9));
      expect(c.sampleCount, 1);
    });

    test('all-naive year would be 1600 km / 110 L = 14.545', () {
      final pairs = naivePairs(_f1).where((p) => _year2026.contains(p.endDate));
      final km = pairs.fold<int>(0, (sum, p) => sum + p.km);
      final liters = pairs.fold<double>(0, (sum, p) => sum + p.liters);
      expect(km, 1600);
      expect(liters, 110);
      expect(km / liters, closeTo(14.545, 0.0005));
    });
  });

  group('consumptionFor (F2, naive only)', () {
    test('2026: 900 km / 63 L = 14.286, 2 pairs', () {
      final c = consumptionFor(_f2, _year2026).dataOrNull!;
      expect(c.method, ConsumptionMethod.naive);
      expect(c.km, 900);
      expect(c.liters, 63);
      expect(c.kmPerL, closeTo(14.286, 0.0005));
      expect(c.sampleCount, 2);
    });

    test('March: 450 / 33 = 13.636', () {
      final c = consumptionFor(
        _f2,
        period((2026, 3, 1), (2026, 3, 31)),
      ).dataOrNull!;
      expect(c.kmPerL, closeTo(13.636, 0.0005));
    });

    test('January: no pair ends there', () {
      expect(
        consumptionFor(_f2, january),
        const SectionInsufficient<Consumption>(
          InsufficientReason.noConsumptionPair,
        ),
      );
    });
  });

  group('naivePairs', () {
    test('skip refuels without odometer and drop non-positive distances', () {
      final pairs = naivePairs(_f1);
      expect(pairs.map((p) => p.km), [300, 400, 300, 600]);
    });
  });
}
