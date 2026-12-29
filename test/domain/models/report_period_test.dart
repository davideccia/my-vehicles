import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/report_period.dart';

int _d(int year, int month, int day) =>
    toEpochDay(DateTime.utc(year, month, day));

PeriodBounds _b((int, int, int) from, (int, int, int) to) => PeriodBounds(
  from: _d(from.$1, from.$2, from.$3),
  to: _d(to.$1, to.$2, to.$3),
);

void main() {
  group('ReportPeriod.resolve, today = 2026-12-28', () {
    final today = _d(2026, 12, 28);

    test('this month: 1st of the month to today', () {
      expect(
        ReportPeriod.thisMonth.resolve(today),
        _b((2026, 12, 1), (2026, 12, 28)),
      );
    });

    test('last 12 months: month-aligned, 11 months back', () {
      expect(
        ReportPeriod.last12Months.resolve(today),
        _b((2026, 1, 1), (2026, 12, 28)),
      );
    });

    test('this year: 1 Jan to today', () {
      expect(
        ReportPeriod.thisYear.resolve(today),
        _b((2026, 1, 1), (2026, 12, 28)),
      );
    });

    test('last year: the whole previous calendar year', () {
      expect(
        ReportPeriod.lastYear.resolve(today),
        _b((2025, 1, 1), (2025, 12, 31)),
      );
    });

    test('all time: unbounded', () {
      expect(
        ReportPeriod.allTime.resolve(today),
        const PeriodBounds(from: null, to: null),
      );
    });
  });

  group('ReportPeriod.resolve, today = 2026-01-01', () {
    final today = _d(2026, 1, 1);

    test('this month is one day', () {
      expect(
        ReportPeriod.thisMonth.resolve(today),
        _b((2026, 1, 1), (2026, 1, 1)),
      );
    });

    test('last 12 months crosses the year', () {
      expect(
        ReportPeriod.last12Months.resolve(today),
        _b((2025, 2, 1), (2026, 1, 1)),
      );
    });

    test('this year is one day', () {
      expect(
        ReportPeriod.thisYear.resolve(today),
        _b((2026, 1, 1), (2026, 1, 1)),
      );
    });

    test('last year is 2025', () {
      expect(
        ReportPeriod.lastYear.resolve(today),
        _b((2025, 1, 1), (2025, 12, 31)),
      );
    });
  });

  group('ReportPeriod.resolve, today = 2024-02-29', () {
    final today = _d(2024, 2, 29);

    test('this month ends on the leap day', () {
      expect(
        ReportPeriod.thisMonth.resolve(today),
        _b((2024, 2, 1), (2024, 2, 29)),
      );
    });

    test('last 12 months starts on 1 March of the previous year', () {
      expect(
        ReportPeriod.last12Months.resolve(today),
        _b((2023, 3, 1), (2024, 2, 29)),
      );
    });

    test('this year', () {
      expect(
        ReportPeriod.thisYear.resolve(today),
        _b((2024, 1, 1), (2024, 2, 29)),
      );
    });

    test('last year', () {
      expect(
        ReportPeriod.lastYear.resolve(today),
        _b((2023, 1, 1), (2023, 12, 31)),
      );
    });
  });

  group('CustomPeriod', () {
    final period = CustomPeriod(
      from: DateTime.utc(2026, 1, 10),
      to: DateTime.utc(2026, 1, 15),
    );
    final bounds = period.resolve(_d(2026, 12, 28));

    test('resolves to the picked dates, ignoring today', () {
      expect(bounds, _b((2026, 1, 10), (2026, 1, 15)));
    });

    test('both bounds are inclusive', () {
      expect(bounds.contains(_d(2026, 1, 9)), isFalse);
      expect(bounds.contains(_d(2026, 1, 10)), isTrue);
      expect(bounds.contains(_d(2026, 1, 15)), isTrue);
      expect(bounds.contains(_d(2026, 1, 16)), isFalse);
    });

    test('equal custom periods are equal', () {
      expect(
        period,
        CustomPeriod(
          from: DateTime.utc(2026, 1, 10),
          to: DateTime.utc(2026, 1, 15),
        ),
      );
    });
  });

  test('unbounded bounds contain every day', () {
    const bounds = PeriodBounds(from: null, to: null);
    expect(bounds.contains(-100000), isTrue);
    expect(bounds.contains(100000), isTrue);
  });

  test('presets are distinct and equal to themselves', () {
    expect(ReportPeriod.presets, hasLength(5));
    expect(ReportPeriod.presets.toSet(), hasLength(5));
    expect(ReportPeriod.last12Months, ReportPeriod.defaultPeriod);
  });
}
