/// Chart buckets of a report period (`docs/06-reports.md` §2.3).
library;

import 'dart:math' as math;

import '../epoch_day.dart';
import '../models/report_period.dart';
import '../models/report_results.dart';

export '../models/report_results.dart'
    show BucketGranularity, BucketPlan, ReportBucket;

/// The longest span, in months, charted with monthly buckets.
const int maxMonthlyBuckets = 24;

/// The buckets covering [bounds]: monthly up to [maxMonthlyBuckets] months,
/// else yearly; the first and last are clipped to the period.
///
/// An unbounded side is taken from [recordDates] (the refuel and service
/// dates in vehicle scope): `from` = the earliest, `to` = the later of
/// [today] and the latest. With no records an unbounded period has no
/// buckets.
BucketPlan bucketPlan(
  PeriodBounds bounds, {
  required int today,
  required Iterable<int> recordDates,
}) {
  int? from = bounds.from;
  int? to = bounds.to;
  if (from == null || to == null) {
    if (recordDates.isEmpty) {
      return const BucketPlan(
        granularity: BucketGranularity.month,
        buckets: [],
      );
    }
    from ??= recordDates.reduce(math.min);
    to ??= math.max(today, recordDates.reduce(math.max));
  }
  if (from > to) {
    return const BucketPlan(granularity: BucketGranularity.month, buckets: []);
  }
  final start = fromEpochDay(from);
  final end = fromEpochDay(to);
  final months = (end.year - start.year) * 12 + (end.month - start.month) + 1;
  final buckets = <ReportBucket>[];
  if (months <= maxMonthlyBuckets) {
    for (var i = 0; i < months; i++) {
      // DateTime normalises a month past 12 into the following years.
      final first = DateTime.utc(start.year, start.month + i);
      final range = epochDayRange(first.year, first.month)!;
      buckets.add(
        ReportBucket(
          year: first.year,
          month: first.month,
          from: math.max(range.from, from),
          to: math.min(range.to, to),
        ),
      );
    }
    return BucketPlan(granularity: BucketGranularity.month, buckets: buckets);
  }
  for (var year = start.year; year <= end.year; year++) {
    final range = epochDayRange(year)!;
    buckets.add(
      ReportBucket(
        year: year,
        month: null,
        from: math.max(range.from, from),
        to: math.min(range.to, to),
      ),
    );
  }
  return BucketPlan(granularity: BucketGranularity.year, buckets: buckets);
}
