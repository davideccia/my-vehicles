/// The reports facade: one call computes every section
/// (`docs/06-reports.md` §4).
library;

import '../models/report.dart';
import '../models/report_data.dart';
import '../models/report_filter.dart';
import 'consumption.dart';
import 'expenses.dart';
import 'fuel_price.dart';
import 'km.dart';
import 'refuel_habits.dart';
import 'reminders_summary.dart';
import 'report_scope.dart';
import 'services.dart';
import 'spend.dart';

export '../models/report.dart';

/// Every report section for [filter] over the [data] snapshot, with the
/// current date given as epoch day [today].
///
/// Pure and synchronous: the same inputs always give the same report.
Report buildReport(ReportData data, ReportFilter filter, int today) {
  final scope = ReportScope.of(data, filter, today);
  final kms = kmByVehicle(scope);
  return Report(
    bounds: scope.bounds,
    buckets: scope.buckets,
    spend: spendReport(scope),
    spendTrend: spendTrend(scope),
    km: kmSection(scope, kms),
    costPerKm: costPerKmSection(scope, kms),
    consumption: consumptionSection(scope),
    fuelPrice: fuelPriceSection(scope),
    refuelHabits: refuelHabitsSection(scope),
    serviceTypes: serviceTypesSection(scope),
    lastServices: lastServicesSection(scope),
    biggestExpenses: biggestExpensesSection(scope),
    reminders: remindersSummarySection(scope),
  );
}
