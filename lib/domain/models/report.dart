import 'report_period.dart';
import 'report_results.dart';
import 'report_section.dart';

/// Every section of the Reports tab for one filter and data snapshot, built by
/// `buildReport`.
class const Report({
  /// The period's resolved bounds.
  required final PeriodBounds bounds,

  /// The chart buckets shared by the trend series.
  required final BucketPlan buckets,

  /// Never empty.
  required final SpendReport spend,

  required final ReportSection<SpendTrend> spendTrend,

  required final ReportSection<KmReport> km,

  required final ReportSection<CostPerKmReport> costPerKm,

  required final ReportSection<ConsumptionReport> consumption,

  /// One group per (fuel type, fuel unit), in `FuelType` order.
  required final ReportSection<List<FuelPriceGroup>> fuelPrice,

  required final ReportSection<RefuelHabitsReport> refuelHabits,

  /// Total desc, then label.
  required final ReportSection<List<ServiceTypeSpend>> serviceTypes,

  /// Date desc; with all vehicles grouped by vehicle name.
  required final ReportSection<List<LastServiceRow>> lastServices,

  required final ReportSection<BiggestExpenses> biggestExpenses,

  required final ReportSection<RemindersSummary> reminders,
}) {
  /// Whether the period holds no refuel and no service in scope: the
  /// screen then shows one notice instead of the period-scoped sections.
  bool get noRecordsInPeriod =>
      spend.refuelCount == 0 && spend.serviceCount == 0;

  /// The days the report actually covers, for showing the period's range:
  /// [bounds] when bounded, else the range of the chart [buckets] (for All
  /// time, the earliest record in vehicle scope to the later of today and
  /// the latest record); null when an unbounded period has no records.
  PeriodBounds? get effectiveBounds {
    if (bounds case PeriodBounds(from: _?, to: _?)) return bounds;
    final all = buckets.buckets;
    if (all.isEmpty) return null;
    return PeriodBounds(from: all.first.from, to: all.last.to);
  }
}
