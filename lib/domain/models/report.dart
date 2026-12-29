import 'report_period.dart';
import 'report_results.dart';
import 'report_section.dart';

/// Every section of the Reports tab for one filter and data snapshot
/// (`docs/06-reports.md` §4), built by `buildReport`.
class const Report({
  /// The period's resolved bounds.
  required final PeriodBounds bounds,

  /// The chart buckets shared by the trend series.
  required final BucketPlan buckets,

  /// §4.1, never empty.
  required final SpendReport spend,

  /// §4.2.
  required final ReportSection<SpendTrend> spendTrend,

  /// §4.3.
  required final ReportSection<KmReport> km,

  /// §4.4.
  required final ReportSection<CostPerKmReport> costPerKm,

  /// §4.5.
  required final ReportSection<ConsumptionReport> consumption,

  /// §4.6: one group per (fuel type, fuel unit), in `FuelType` order.
  required final ReportSection<List<FuelPriceGroup>> fuelPrice,

  /// §4.7.
  required final ReportSection<RefuelHabitsReport> refuelHabits,

  /// §4.8: total desc, then label.
  required final ReportSection<List<ServiceTypeSpend>> serviceTypes,

  /// §4.9: date desc; with all vehicles grouped by vehicle name.
  required final ReportSection<List<LastServiceRow>> lastServices,

  /// §4.10.
  required final ReportSection<BiggestExpenses> biggestExpenses,

  /// §4.11.
  required final ReportSection<RemindersSummary> reminders,
});
