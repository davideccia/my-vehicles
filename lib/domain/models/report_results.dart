/// The values each report section exposes (`docs/06-reports.md` §4, §7).
///
/// Amounts are in euro and every value is unrounded: rounding happens only
/// at display.
library;

import '../reminder_progress.dart';
import 'fuel_type.dart';
import 'fuel_unit.dart';
import 'odometer_reading.dart';
import 'report_section.dart';
import 'vehicle.dart';
import 'vehicle_refuel.dart';
import 'vehicle_service.dart';
import 'vehicle_service_reminder.dart';
import 'vehicle_service_type.dart';

/// The km a vehicle drove in a period (§3.3, §4.3).
class const KmDriven({
  /// The reading the distance starts from.
  required final OdometerReading start,

  /// The reading the distance ends at.
  required final OdometerReading end,

  /// `end.odometer - start.odometer`, never negative.
  required final int km,

  /// `km × 30.4375 / (end.date − start.date)`, null when the two readings
  /// share a date.
  required final double? kmPerMonth,
}) {
  @override
  bool operator ==(Object other) =>
      other is KmDriven &&
      other.start == start &&
      other.end == end &&
      other.km == km &&
      other.kmPerMonth == kmPerMonth;

  @override
  int get hashCode => Object.hash(start, end, km, kmPerMonth);

  @override
  String toString() =>
      'KmDriven(km: $km, kmPerMonth: $kmPerMonth, start: $start, end: $end)';
}

/// How a consumption figure was measured (§4.5).
enum ConsumptionMethod {
  /// Between two full tanks: exact.
  fullToFull,

  /// Between consecutive refuels with odometer: an estimate, labelled so.
  naive,
}

/// One consumption measurement: a full-to-full segment or a naive pair.
class const ConsumptionSample({
  /// The epoch day of the refuel that closes the sample; the sample belongs
  /// to the period (or chart bucket) containing it.
  required final int endDate,

  /// The km driven, greater than 0.
  required final int km,

  /// The fuel burnt over [km], in the vehicle's fuel unit.
  required final double liters,
}) {
  /// [km] per unit of fuel.
  double get kmPerL => km / liters;

  @override
  bool operator ==(Object other) =>
      other is ConsumptionSample &&
      other.endDate == endDate &&
      other.km == km &&
      other.liters == liters;

  @override
  int get hashCode => Object.hash(endDate, km, liters);

  @override
  String toString() =>
      'ConsumptionSample(endDate: $endDate, km: $km, liters: $liters)';
}

/// A vehicle's consumption over a period (§4.5).
class const Consumption({
  /// The km of the samples.
  required final int km,

  /// The fuel of the samples, in the vehicle's fuel unit.
  required final double liters,

  /// How the samples were taken.
  required final ConsumptionMethod method,

  /// The number of segments or pairs.
  required final int sampleCount,
}) {
  /// km per unit of fuel: the headline value.
  double get kmPerL => km / liters;

  /// Units of fuel per 100 km: the secondary value.
  double get lPer100km => liters / km * 100;

  @override
  bool operator ==(Object other) =>
      other is Consumption &&
      other.km == km &&
      other.liters == liters &&
      other.method == method &&
      other.sampleCount == sampleCount;

  @override
  int get hashCode => Object.hash(km, liters, method, sampleCount);

  @override
  String toString() =>
      'Consumption(km: $km, liters: $liters, method: $method, '
      'sampleCount: $sampleCount)';
}

/// The size of a chart bucket (§2.3).
enum BucketGranularity {
  /// One calendar month.
  month,

  /// One calendar year.
  year,
}

/// One chart bucket: a calendar month or year, clipped to the period.
class const ReportBucket({
  /// The calendar year.
  required final int year,

  /// The calendar month (1–12), null for a yearly bucket.
  required final int? month,

  /// The first epoch day included.
  required final int from,

  /// The last epoch day included.
  required final int to,
}) {
  @override
  bool operator ==(Object other) =>
      other is ReportBucket &&
      other.year == year &&
      other.month == month &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(year, month, from, to);

  @override
  String toString() =>
      'ReportBucket(year: $year, month: $month, from: $from, to: $to)';
}

/// The chart buckets of a report: contiguous, in date order.
class const BucketPlan({
  /// Monthly or yearly.
  required final BucketGranularity granularity,

  /// The buckets, empty when there is nothing to chart.
  required final List<ReportBucket> buckets,
}) {
  /// The index in [buckets] of the bucket containing epoch day [day], or
  /// null when no bucket contains it.
  int? indexOf(int day) {
    var low = 0;
    var high = buckets.length - 1;
    while (low <= high) {
      final mid = (low + high) >> 1;
      final bucket = buckets[mid];
      if (day < bucket.from) {
        high = mid - 1;
      } else if (day > bucket.to) {
        low = mid + 1;
      } else {
        return mid;
      }
    }
    return null;
  }

  @override
  String toString() =>
      'BucketPlan(granularity: $granularity, buckets: $buckets)';
}

// §4.1 Spend.

/// One vehicle's spend in the period.
class const VehicleSpend({
  /// The vehicle.
  required final Vehicle vehicle,

  /// Σ refuel `total_price`.
  required final double fuel,

  /// Σ service `amount`.
  required final double services,

  /// The number of refuels.
  required final int refuelCount,

  /// The number of services.
  required final int serviceCount,
}) {
  /// [fuel] + [services].
  double get total => fuel + services;
}

/// What was spent in the period, on fuel and on services (§4.1). Never
/// empty: no records means €0.
class const SpendReport({
  /// Σ refuel `total_price` in scope.
  required final double fuel,

  /// Σ service `amount` in scope.
  required final double services,

  /// The number of refuels in scope.
  required final int refuelCount,

  /// The number of services in scope.
  required final int serviceCount,

  /// With all vehicles, one row per vehicle with at least one record,
  /// sorted by total desc then name; empty for a single vehicle.
  required final List<VehicleSpend> rows,
}) {
  /// [fuel] + [services].
  double get total => fuel + services;
}

// §4.2 Spending trend.

/// Fuel and service amounts in euro.
class const SpendAmounts({
  /// Σ refuel `total_price`.
  required final double fuel,

  /// Σ service `amount`.
  required final double services,
}) {
  /// [fuel] + [services].
  double get total => fuel + services;

  @override
  bool operator ==(Object other) =>
      other is SpendAmounts && other.fuel == fuel && other.services == services;

  @override
  int get hashCode => Object.hash(fuel, services);

  @override
  String toString() => 'SpendAmounts(fuel: $fuel, services: $services)';
}

/// The spend of one chart bucket.
class const SpendTrendPoint({
  /// The bucket.
  required final ReportBucket bucket,

  /// Σ refuel `total_price` in the bucket, 0 when none.
  required final double fuel,

  /// Σ service `amount` in the bucket, 0 when none.
  required final double services,

  /// With all vehicles, the amounts per vehicle id for every vehicle with
  /// records in the period (0 when none in this bucket); null for a single
  /// vehicle.
  required final Map<String, SpendAmounts>? byVehicle,
});

/// Spend over time (§4.2).
class const SpendTrend({
  /// Monthly or yearly buckets.
  required final BucketGranularity granularity,

  /// One point per bucket, in date order.
  required final List<SpendTrendPoint> points,
});

// §4.3 Km driven.

/// One vehicle's km in the period.
class const VehicleKmRow({
  /// The vehicle.
  required final Vehicle vehicle,

  /// Its km, or why they are undefined.
  required final ReportSection<KmDriven> km,
});

/// How much was driven (§4.3).
class const KmReport({
  /// One row per vehicle in scope (one for a single vehicle), defined km
  /// desc, then name; undefined km last.
  required final List<VehicleKmRow> rows,

  /// Σ km of the vehicles whose km is defined; null when none has.
  required final int? fleetKm,

  /// Σ km per month of the vehicles that have one; null when none has.
  required final double? fleetKmPerMonth,
});

// §4.4 Cost per km.

/// Costs over a distance, for one vehicle or summed over the fleet.
class const CostPerKm({
  /// The km driven, greater than 0.
  required final int km,

  /// Σ refuel `total_price` in the period.
  required final double fuel,

  /// Σ service `amount` in the period.
  required final double services,
}) {
  /// Fuel euro per km.
  double get fuelPerKm => fuel / km;

  /// Fuel plus services euro per km.
  double get runningPerKm => (fuel + services) / km;

  @override
  bool operator ==(Object other) =>
      other is CostPerKm &&
      other.km == km &&
      other.fuel == fuel &&
      other.services == services;

  @override
  int get hashCode => Object.hash(km, fuel, services);

  @override
  String toString() => 'CostPerKm(km: $km, fuel: $fuel, services: $services)';
}

/// One vehicle's cost per km.
class const VehicleCostPerKmRow({
  /// The vehicle.
  required final Vehicle vehicle,

  /// Its cost per km, or why it is undefined
  /// ([InsufficientReason.zeroKm] or a km reason).
  required final ReportSection<CostPerKm> value,
});

/// What each km costs (§4.4).
class const CostPerKmReport({
  /// Summed over the vehicles with km > 0 only; null when none has
  /// (All vehicles only: a single vehicle is then Insufficient).
  required final CostPerKm? fleet,

  /// One row per vehicle in scope, running cost per km desc, then name;
  /// undefined values last.
  required final List<VehicleCostPerKmRow> rows,

  /// Vehicles with costs in the period but no usable km, left out of
  /// [fleet] (for a footnote).
  required final int excludedVehicleCount,
});

// §4.5 Consumption.

/// One vehicle's consumption.
class const VehicleConsumptionRow({
  /// The vehicle.
  required final Vehicle vehicle,

  /// Its consumption, or why it is undefined.
  required final ReportSection<Consumption> consumption,
}) {
  /// The unit of the vehicle's fuel quantities.
  FuelUnit get unit => vehicle.fuelUnit;
}

/// Real consumption (§4.5). No fleet value.
class const ConsumptionReport({
  /// One row per vehicle with refuels in the period, by name.
  required final List<VehicleConsumptionRow> rows,

  /// For a single vehicle, km per unit of fuel per chart bucket (null =
  /// no sample in the bucket); null with all vehicles.
  required final List<double?>? trend,
});

// §4.6 Fuel price.

/// The prices paid for one fuel type and unit.
class const FuelPriceGroup({
  /// The fuel.
  required final FuelType fuelType,

  /// The unit its quantities are in.
  required final FuelUnit fuelUnit,

  /// Σ `total_price` of the group's refuels.
  required final double totalPrice,

  /// Σ quantity of the group's refuels, greater than 0.
  required final double liters,

  /// The lowest entered `unit_price`.
  required final double minUnitPrice,

  /// The highest entered `unit_price`.
  required final double maxUnitPrice,

  /// The number of refuels.
  required final int refuelCount,

  /// The volume-weighted price per chart bucket; null = no refuel.
  required final List<double?> trend,
}) {
  /// The volume-weighted average price: [totalPrice] / [liters].
  double get avgPrice => totalPrice / liters;
}

// §4.7 Refuel habits.

/// One vehicle's refuel habits in the period.
class const VehicleRefuelHabits({
  /// The vehicle.
  required final Vehicle vehicle,

  /// The number of refuels, at least 1.
  required final int count,

  /// Σ quantity, in the vehicle's fuel unit.
  required final double liters,

  /// Σ `total_price`.
  required final double totalPrice,

  /// `(last date − first date) / (count − 1)` in days, or
  /// [InsufficientReason.oneRefuel].
  required final ReportSection<double> avgDaysBetween,
}) {
  /// The unit of [liters].
  FuelUnit get unit => vehicle.fuelUnit;

  /// [liters] / [count].
  double get avgLitersPerRefuel => liters / count;

  /// [totalPrice] / [count].
  double get avgSpendPerRefuel => totalPrice / count;
}

/// Refuel habits (§4.7).
class const RefuelHabitsReport({
  /// One row per vehicle with refuels, count desc then name.
  required final List<VehicleRefuelHabits> rows,

  /// The number of refuels in scope.
  required final int count,

  /// Σ `total_price` in scope.
  required final double totalPrice,

  /// Σ quantity per fuel unit: quantities in different units are never
  /// added together.
  required final Map<FuelUnit, double> litersByUnit,
}) {
  /// [totalPrice] / [count].
  double get avgSpendPerRefuel => totalPrice / count;
}

// §4.8 Spend by service type.

/// What was spent on one service type in the period.
class const ServiceTypeSpend({
  /// The service type id.
  required final String typeId,

  /// The service type, null when no type row has [typeId] (shown as an
  /// unknown type).
  required final VehicleServiceType? type,

  /// Σ `amount`.
  required final double total,

  /// The number of services.
  required final int count,

  /// [total] / Σ every service in the period, 0 when that is 0.
  required final double share,
});

// §4.9 Last service per type.

/// The latest service of one type on one vehicle.
class const LastServiceRow({
  /// The vehicle.
  required final Vehicle vehicle,

  /// The latest service (by date, odometer, id).
  required final VehicleService service,

  /// Its service type, null when unknown.
  required final VehicleServiceType? type,

  /// Days from the service to today, 0 for a future date.
  required final int daysSince,

  /// The vehicle's current odometer minus the service's, null when the
  /// service has no odometer or the difference is negative.
  required final int? kmSince,
});

// §4.10 Biggest expenses.

/// A refuel with its vehicle.
class const RefuelExpense({
  /// The refuel.
  required final VehicleRefuel refuel,

  /// Its vehicle.
  required final Vehicle vehicle,
});

/// A service with its vehicle and type.
class const ServiceExpense({
  /// The service.
  required final VehicleService service,

  /// Its vehicle.
  required final Vehicle vehicle,

  /// Its service type, null when unknown.
  required final VehicleServiceType? type,
});

/// The biggest single expenses in the period (§4.10); each null when
/// there is no record of its kind.
class const BiggestExpenses({
  /// The refuel with the highest `total_price`.
  required final RefuelExpense? topRefuelByTotal,

  /// The refuel with the highest `unit_price`.
  required final RefuelExpense? topRefuelByUnitPrice,

  /// The service with the highest `amount`.
  required final ServiceExpense? topService,
});

// §4.11 Reminders summary.

/// A reminder with its context and progress.
class const ReminderWithProgress({
  /// The reminder.
  required final VehicleServiceReminder reminder,

  /// Its vehicle.
  required final Vehicle vehicle,

  /// Its service type, null when unknown.
  required final VehicleServiceType? type,

  /// Its progress, as the Reminders screen computes it.
  required final ReminderProgress progress,
});

/// Whether any maintenance is due (§4.11).
class const RemindersSummary({
  /// Reminders whose recommended odometer has been reached.
  required final int overdueCount,

  /// Reminders at [ReminderStatus.dueSoon].
  required final int dueSoonCount,

  /// Reminders in scope.
  required final int total,

  /// The non-overdue reminder with the fewest km left, null when every
  /// reminder is overdue.
  required final ReminderWithProgress? next,
});
