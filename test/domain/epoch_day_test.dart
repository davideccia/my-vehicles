import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/epoch_day.dart';

void main() {
  group('dateOnly', () {
    test('keeps the local calendar date at UTC midnight', () {
      expect(
        dateOnly(DateTime(2026, 12, 28, 23, 59)),
        DateTime.utc(2026, 12, 28),
      );
    });

    test('drops the time of a UTC date', () {
      expect(
        dateOnly(DateTime.utc(2024, 2, 29, 12)),
        DateTime.utc(2024, 2, 29),
      );
    });
  });

  group('toEpochDay', () {
    test('1970-01-01 is day 0', () {
      expect(toEpochDay(DateTime.utc(1970)), 0);
    });

    test('2024-01-15 is day 19737', () {
      expect(toEpochDay(DateTime.utc(2024, 1, 15)), 19737);
    });

    test('dates before the epoch are negative', () {
      expect(toEpochDay(DateTime.utc(1969, 12, 31)), -1);
    });

    test('ignores the time of day', () {
      expect(toEpochDay(DateTime.utc(2024, 1, 15, 23, 59, 59, 999)), 19737);
    });

    test('uses the calendar date of a local DateTime near midnight', () {
      // Whatever the machine timezone, the local calendar date is kept: a
      // UTC conversion would shift these to the previous or next day.
      expect(toEpochDay(DateTime(2024, 1, 15)), 19737);
      expect(toEpochDay(DateTime(2024, 1, 15, 0, 0, 1)), 19737);
      expect(toEpochDay(DateTime(2024, 1, 15, 23, 59, 59)), 19737);
    });
  });

  group('fromEpochDay', () {
    test('day 0 is 1970-01-01 UTC midnight', () {
      final date = fromEpochDay(0);
      expect(date, DateTime.utc(1970));
      expect(date.isUtc, isTrue);
    });

    test('day 19737 is 2024-01-15', () {
      expect(fromEpochDay(19737), DateTime.utc(2024, 1, 15));
    });

    test('round trips with toEpochDay', () {
      for (final day in [-400, -1, 0, 1, 365, 11016, 19737, 20000, 50000]) {
        expect(toEpochDay(fromEpochDay(day)), day);
      }
    });
  });

  group('epochDayRange', () {
    test('null year means no restriction', () {
      expect(epochDayRange(null), isNull);
      expect(epochDayRange(null, 3), isNull);
    });

    test('whole year spans January 1 to December 31', () {
      expect(epochDayRange(2024), (
        from: toEpochDay(DateTime.utc(2024)),
        to: toEpochDay(DateTime.utc(2024, 12, 31)),
      ));
    });

    test('February of a leap year ends on the 29th', () {
      expect(epochDayRange(2024, 2), (
        from: toEpochDay(DateTime.utc(2024, 2)),
        to: toEpochDay(DateTime.utc(2024, 2, 29)),
      ));
    });

    test('February of a common year ends on the 28th', () {
      expect(epochDayRange(2023, 2)?.to, toEpochDay(DateTime.utc(2023, 2, 28)));
    });

    test('December ends on the 31st of the same year', () {
      expect(epochDayRange(2023, 12), (
        from: toEpochDay(DateTime.utc(2023, 12)),
        to: toEpochDay(DateTime.utc(2023, 12, 31)),
      ));
    });

    test('rejects a month outside 1..12', () {
      expect(() => epochDayRange(2024, 0), throwsRangeError);
      expect(() => epochDayRange(2024, 13), throwsRangeError);
    });
  });
}
