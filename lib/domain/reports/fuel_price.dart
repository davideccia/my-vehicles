/// What fuel costs (`docs/06-reports.md` §4.6).
library;

import '../epoch_day.dart';
import '../models/fuel_type.dart';
import '../models/fuel_unit.dart';
import '../models/report_results.dart';
import '../models/report_section.dart';
import 'report_scope.dart';

/// Fuel prices in the period per (fuel type, fuel unit) of the refuelled
/// vehicle, in [FuelType] then [FuelUnit] declaration order. Quantities of
/// different units never mix. Empty when there is no refuel in the period.
ReportSection<List<FuelPriceGroup>> fuelPriceSection(ReportScope scope) {
  if (scope.refuelsInPeriod.isEmpty) return const SectionEmpty();
  final plan = scope.buckets;
  final n = plan.buckets.length;
  final groups = <(FuelType, FuelUnit), _Group>{};
  for (final r in scope.refuelsInPeriod) {
    final v = scope.vehicle(r.vehicleId);
    final g = groups[(v.fuelType, v.fuelUnit)] ??= _Group(n);
    g.totalPrice += r.totalPrice;
    g.liters += r.liters;
    g.count++;
    if (g.min == null || r.unitPrice < g.min!) g.min = r.unitPrice;
    if (g.max == null || r.unitPrice > g.max!) g.max = r.unitPrice;
    final i = plan.indexOf(toEpochDay(r.date));
    if (i != null) {
      g.bucketPrice[i] += r.totalPrice;
      g.bucketLiters[i] += r.liters;
    }
  }
  final keys = groups.keys.where((k) => groups[k]!.liters > 0).toList()
    ..sort((a, b) {
      final byType = a.$1.index.compareTo(b.$1.index);
      return byType != 0 ? byType : a.$2.index.compareTo(b.$2.index);
    });
  if (keys.isEmpty) return const SectionEmpty();
  return SectionReady([
    for (final key in keys)
      if (groups[key] case final g?)
        FuelPriceGroup(
          fuelType: key.$1,
          fuelUnit: key.$2,
          totalPrice: g.totalPrice,
          liters: g.liters,
          minUnitPrice: g.min!,
          maxUnitPrice: g.max!,
          refuelCount: g.count,
          trend: [
            for (var i = 0; i < n; i++)
              g.bucketLiters[i] > 0
                  ? g.bucketPrice[i] / g.bucketLiters[i]
                  : null,
          ],
        ),
  ]);
}

class _Group {
  _Group(int buckets)
    : bucketPrice = List.filled(buckets, 0),
      bucketLiters = List.filled(buckets, 0);

  double totalPrice = 0;
  double liters = 0;
  int count = 0;
  double? min;
  double? max;
  final List<double> bucketPrice;
  final List<double> bucketLiters;
}
