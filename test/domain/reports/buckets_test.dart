import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/report_period.dart';
import 'package:my_vehicles/domain/reports/buckets.dart';

import 'report_fixtures.dart';

void main() {
  final today = day(2026, 12, 28);

  test('last 12 months: 12 monthly buckets, the last one partial', () {
    final plan = bucketPlan(
      ReportPeriod.last12Months.resolve(today),
      today: today,
      recordDates: const [],
    );
    expect(plan.granularity, BucketGranularity.month);
    expect(plan.buckets, hasLength(12));
    expect(plan.buckets.first.from, day(2026, 1, 1));
    expect(plan.buckets.first.to, day(2026, 1, 31));
    expect((plan.buckets.first.year, plan.buckets.first.month), (2026, 1));
    expect(plan.buckets.last.from, day(2026, 12, 1));
    expect(plan.buckets.last.to, day(2026, 12, 28));
  });

  test('24 months stay monthly', () {
    final plan = bucketPlan(
      period((2025, 1, 15), (2026, 12, 10)),
      today: today,
      recordDates: const [],
    );
    expect(plan.granularity, BucketGranularity.month);
    expect(plan.buckets, hasLength(24));
    expect(plan.buckets.first.from, day(2025, 1, 15));
    expect(plan.buckets.last.to, day(2026, 12, 10));
  });

  test('25 months switch to yearly buckets', () {
    final plan = bucketPlan(
      period((2024, 12, 1), (2026, 12, 31)),
      today: today,
      recordDates: const [],
    );
    expect(plan.granularity, BucketGranularity.year);
    expect(plan.buckets.map((b) => (b.year, b.month)), [
      (2024, null),
      (2025, null),
      (2026, null),
    ]);
    expect(plan.buckets.first.from, day(2024, 12, 1));
    expect(plan.buckets.first.to, day(2024, 12, 31));
    expect(plan.buckets[1].from, day(2025, 1, 1));
    expect(plan.buckets[1].to, day(2025, 12, 31));
  });

  test('all time: from the earliest record to max(today, latest)', () {
    final plan = bucketPlan(
      allTime,
      today: today,
      recordDates: [day(2025, 6, 10), day(2024, 3, 10), day(2027, 2, 1)],
    );
    expect(plan.granularity, BucketGranularity.year);
    expect(plan.buckets.map((b) => b.year), [2024, 2025, 2026, 2027]);
    expect(plan.buckets.first.from, day(2024, 3, 10));
    expect(plan.buckets.last.to, day(2027, 2, 1));
  });

  test('all time with only past records ends today', () {
    final plan = bucketPlan(
      allTime,
      today: today,
      recordDates: [day(2026, 11, 5)],
    );
    expect(plan.granularity, BucketGranularity.month);
    expect(plan.buckets, hasLength(2));
    expect(plan.buckets.last.to, today);
  });

  test('all time without records has no buckets', () {
    final plan = bucketPlan(allTime, today: today, recordDates: const []);
    expect(plan.buckets, isEmpty);
  });

  test('indexOf finds the bucket of a day, null outside', () {
    final plan = bucketPlan(
      ReportPeriod.last12Months.resolve(today),
      today: today,
      recordDates: const [],
    );
    expect(plan.indexOf(day(2026, 1, 1)), 0);
    expect(plan.indexOf(day(2026, 3, 31)), 2);
    expect(plan.indexOf(day(2026, 12, 28)), 11);
    expect(plan.indexOf(day(2025, 12, 31)), isNull);
    expect(plan.indexOf(day(2026, 12, 29)), isNull);
  });
}
