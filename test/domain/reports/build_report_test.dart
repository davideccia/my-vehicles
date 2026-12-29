import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/report_data.dart';
import 'package:my_vehicles/domain/models/report_filter.dart';
import 'package:my_vehicles/domain/models/report_period.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_refuel.dart';
import 'package:my_vehicles/domain/models/vehicle_service.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/domain/reports/build_report.dart';

import 'report_fixtures.dart';

final _today = day(2026, 12, 28);

final _januaryPeriod = CustomPeriod(
  from: DateTime.utc(2026, 1, 1),
  to: DateTime.utc(2026, 1, 31),
);

ReportData _data({
  List<Vehicle> vehicles = const [],
  List<VehicleRefuel> refuels = const [],
  List<VehicleService> services = const [],
  List<VehicleServiceType> serviceTypes = const [],
  List<VehicleServiceReminder> reminders = const [],
}) => ReportData(
  vehicles: vehicles,
  refuels: refuels,
  services: services,
  serviceTypes: serviceTypes,
  reminders: reminders,
);

/// The F3/F4 data set: vehicles C, D, E.
final _f3 = _data(
  vehicles: [vehicleE, vehicleD, vehicleC],
  refuels: [...refuelsC, refuelD, refuelE],
  services: servicesC,
);

Report _build(
  ReportData data, {
  String? vehicleId,
  ReportPeriod period = ReportPeriod.last12Months,
  int? today,
}) => buildReport(
  data,
  ReportFilter(vehicleId: vehicleId, period: period),
  today ?? _today,
);

void main() {
  group('F4 cost per km, January', () {
    final report = _build(_f3, period: _januaryPeriod);
    final costs = report.costPerKm.dataOrNull!;

    test('vehicle C: fuel 115 and services 150 over 1500 km', () {
      final c = costs.rows.firstWhere((r) => r.vehicle.id == 'C');
      final value = c.value.dataOrNull!;
      expect(value.fuel, closeTo(115.00, 1e-9));
      expect(value.services, closeTo(150.00, 1e-9));
      expect(value.fuelPerKm, closeTo(0.0767, 0.00005));
      expect(value.runningPerKm, closeTo(0.1767, 0.00005));
    });

    test('vehicle D: 30 / 400 = 0.075 both', () {
      final d = costs.rows.firstWhere((r) => r.vehicle.id == 'D');
      expect(d.value.dataOrNull!.fuelPerKm, closeTo(0.075, 1e-9));
      expect(d.value.dataOrNull!.runningPerKm, closeTo(0.075, 1e-9));
    });

    test('vehicle E: no reading in P', () {
      final e = costs.rows.firstWhere((r) => r.vehicle.id == 'E');
      expect(
        e.value,
        const SectionInsufficient<CostPerKm>(
          InsufficientReason.noReadingInPeriod,
        ),
      );
    });

    test('fleet: only vehicles with km > 0, E excluded', () {
      expect(costs.fleet!.fuelPerKm, closeTo(0.0763, 0.00005));
      expect(costs.fleet!.runningPerKm, closeTo(0.1553, 0.00005));
      expect(costs.fleet!.km, 1900);
      expect(costs.excludedVehicleCount, 1);
    });

    test('rows sorted by running cost per km desc, insufficient last', () {
      expect(costs.rows.map((r) => r.vehicle.id), ['C', 'D', 'E']);
    });

    test('spend fleet fuel still counts E: 165.00', () {
      expect(report.spend.fuel, closeTo(165.00, 1e-9));
      expect(report.spend.services, closeTo(150.00, 1e-9));
      expect(report.spend.total, closeTo(315.00, 1e-9));
      expect(report.spend.refuelCount, 4);
      expect(report.spend.serviceCount, 1);
    });

    test('a single vehicle with zero km is Insufficient(zeroKm)', () {
      final data = _data(
        vehicles: [vehicle('X')],
        refuels: [
          refuel('a', 'X', (2025, 12, 1), odometer: 5000),
          refuel('b', 'X', (2026, 1, 10), odometer: 5000),
        ],
      );
      expect(
        _build(data, vehicleId: 'X', period: _januaryPeriod).costPerKm,
        const SectionInsufficient<CostPerKmReport>(InsufficientReason.zeroKm),
      );
    });

    test('all vehicles without usable km keep rows, no fleet value', () {
      final data = _data(
        vehicles: [vehicle('X'), vehicleE],
        refuels: [
          refuel('a', 'X', (2025, 12, 1), odometer: 5000),
          refuel('b', 'X', (2026, 1, 10), odometer: 5000),
          refuelE,
        ],
      );
      final costs = _build(data, period: _januaryPeriod).costPerKm.dataOrNull!;
      expect(costs.fleet, isNull);
      expect(costs.excludedVehicleCount, 2);
      expect(
        {for (final r in costs.rows) r.vehicle.id: r.value},
        {
          'X': const SectionInsufficient<CostPerKm>(InsufficientReason.zeroKm),
          'E': const SectionInsufficient<CostPerKm>(
            InsufficientReason.noReadingInPeriod,
          ),
        },
      );
    });

    test('a single vehicle with km > 0 is Ready', () {
      final single = _build(_f3, vehicleId: 'C', period: _januaryPeriod);
      final data = single.costPerKm.dataOrNull!;
      expect(data.fleet!.runningPerKm, closeTo(265 / 1500, 1e-9));
      expect(data.rows, hasLength(1));
    });
  });

  group('km driven', () {
    test('fleet: sum of defined km and of km per month (F3, January)', () {
      final km = _build(_f3, period: _januaryPeriod).km.dataOrNull!;
      expect(km.fleetKm, 1900);
      // C: 1500 km over 31 days; D: 400 km over 18 days.
      expect(
        km.fleetKmPerMonth,
        closeTo(1500 * 30.4375 / 31 + 400 * 30.4375 / 18, 1e-9),
      );
      expect(km.rows.map((r) => r.vehicle.id), ['C', 'D', 'E']);
      expect(
        km.rows.last.km,
        const SectionInsufficient<KmDriven>(
          InsufficientReason.noReadingInPeriod,
        ),
      );
    });

    test('single vehicle with undefined km is Insufficient', () {
      expect(
        _build(_f3, vehicleId: 'E', period: _januaryPeriod).km,
        const SectionInsufficient<KmReport>(
          InsufficientReason.noReadingInPeriod,
        ),
      );
    });

    test('all vehicles without any defined km keep per-vehicle rows', () {
      final data = _data(vehicles: [vehicleE], refuels: [refuelE]);
      final km = _build(data, period: _januaryPeriod).km.dataOrNull!;
      expect(km.fleetKm, isNull);
      expect(km.fleetKmPerMonth, isNull);
      expect(km.rows.map((r) => r.vehicle.id), ['E']);
      expect(
        km.rows.single.km,
        const SectionInsufficient<KmDriven>(
          InsufficientReason.noReadingInPeriod,
        ),
      );
    });
  });

  group('spend', () {
    test('all vehicles: rows for vehicles with records, total desc', () {
      final spend = _build(_f3, period: _januaryPeriod).spend;
      expect(spend.rows.map((r) => (r.vehicle.id, r.total)), [
        ('C', 265.0),
        ('D', 30.0),
        ('E', 20.0),
      ]);
    });

    test('single vehicle: totals of that vehicle, no rows', () {
      final spend = _build(_f3, vehicleId: 'C', period: _januaryPeriod).spend;
      expect(spend.fuel, closeTo(115, 1e-9));
      expect(spend.services, closeTo(150, 1e-9));
      expect(spend.rows, isEmpty);
    });

    test('no records: €0, never empty', () {
      final spend = _build(_data(vehicles: [vehicleC])).spend;
      expect(spend.total, 0);
      expect(spend.refuelCount, 0);
    });

    test('orphan rows (unknown vehicle) are ignored', () {
      final data = _data(
        vehicles: [vehicleC],
        refuels: [refuel('z', 'Z', (2026, 1, 10), totalPrice: 999)],
        services: [service('zs', 'Z', (2026, 1, 10), amount: 999)],
      );
      final report = _build(data, period: _januaryPeriod);
      expect(report.spend.total, 0);
      expect(report.biggestExpenses, isA<SectionEmpty<BiggestExpenses>>());
    });
  });

  group('spending trend', () {
    test('January custom period: one monthly bucket with per-vehicle', () {
      final trend = _build(_f3, period: _januaryPeriod).spendTrend.dataOrNull!;
      expect(trend.granularity, BucketGranularity.month);
      expect(trend.points, hasLength(1));
      final point = trend.points.single;
      expect(point.fuel, closeTo(165, 1e-9));
      expect(point.services, closeTo(150, 1e-9));
      expect(point.byVehicle!['C']!.fuel, closeTo(115, 1e-9));
      expect(point.byVehicle!['C']!.services, closeTo(150, 1e-9));
      expect(point.byVehicle!['D']!.services, 0);
    });

    test('last 12 months: 12 buckets, empty ones at 0', () {
      final trend = _build(_f3, vehicleId: 'C').spendTrend.dataOrNull!;
      expect(trend.points, hasLength(12));
      expect(trend.points[0].fuel, closeTo(115, 1e-9));
      expect(trend.points[1].fuel, closeTo(50, 1e-9));
      expect(trend.points[2].fuel, 0);
      expect(trend.points[0].byVehicle, isNull);
    });

    test('all time without records: Empty', () {
      final report = _build(
        _data(vehicles: [vehicleC]),
        period: ReportPeriod.allTime,
      );
      expect(report.spendTrend, isA<SectionEmpty<SpendTrend>>());
    });
  });

  group('consumption', () {
    final f1 = [
      refuel(
        'r1',
        'A',
        (2025, 12, 20),
        odometer: 10000,
        liters: 40,
        tankStatus: 100,
      ),
      refuel(
        'r2',
        'A',
        (2026, 1, 10),
        odometer: 10300,
        liters: 20,
        tankStatus: 50,
      ),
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
      refuel(
        'r6',
        'A',
        (2026, 3, 5),
        odometer: 11600,
        liters: 35,
        tankStatus: 100,
      ),
      refuel(
        'r7',
        'A',
        (2026, 3, 5),
        odometer: 11600,
        liters: 5,
        tankStatus: 100,
      ),
    ];
    final data = _data(
      vehicles: [
        vehicle('A', model: 'Alpha'),
        vehicle('B', model: 'Beta'),
      ],
      refuels: [
        ...f1,
        refuel('b1', 'B', (2026, 1, 5), odometer: 5000, liters: 30),
        refuel('b2', 'B', (2026, 2, 5), odometer: 5450, liters: 30),
      ],
    );

    test('single vehicle: row plus a trend with gaps', () {
      final c = _build(data, vehicleId: 'A').consumption.dataOrNull!;
      expect(
        c.rows.single.consumption.dataOrNull!.kmPerL,
        closeTo(13.333, 0.0005),
      );
      expect(c.rows.single.unit, FuelUnit.liters);
      final trend = c.trend!;
      expect(trend, hasLength(12));
      expect(trend[0], closeTo(14.0, 1e-9));
      expect(trend[1], isNull);
      expect(trend[2], closeTo(900 / 70, 1e-9));
      expect(trend.skip(3), everyElement(isNull));
    });

    test('single vehicle without a sample: Insufficient', () {
      expect(
        _build(data, vehicleId: 'B', period: _januaryPeriod).consumption,
        const SectionInsufficient<ConsumptionReport>(
          InsufficientReason.noConsumptionPair,
        ),
      );
    });

    test('all vehicles: rows by name, no trend', () {
      final c = _build(data).consumption.dataOrNull!;
      expect(c.rows.map((r) => r.vehicle.id), ['A', 'B']);
      expect(c.rows[1].consumption.dataOrNull!.method, ConsumptionMethod.naive);
      expect(c.trend, isNull);
    });

    test('no refuels in P: Empty', () {
      expect(
        _build(
          data,
          period: ReportPeriod.lastYear,
          today: day(2028, 6, 1),
        ).consumption,
        isA<SectionEmpty<ConsumptionReport>>(),
      );
    });
  });

  group('fuel price', () {
    final data = _data(
      vehicles: [
        vehicle('D1', fuelType: FuelType.diesel),
        vehicle('P1'),
      ],
      refuels: [
        refuel(
          'd',
          'D1',
          (2026, 3, 1),
          liters: 30,
          totalPrice: 51,
          unitPrice: 1.7,
        ),
        refuel(
          'p1',
          'P1',
          (2026, 1, 1),
          liters: 40,
          totalPrice: 72,
          unitPrice: 1.8,
        ),
        refuel(
          'p2',
          'P1',
          (2026, 1, 20),
          liters: 20,
          totalPrice: 38,
          unitPrice: 1.9,
        ),
      ],
    );

    test('grouped by fuel type in declaration order, volume-weighted', () {
      final groups = _build(data).fuelPrice.dataOrNull!;
      expect(groups.map((g) => g.fuelType), [FuelType.petrol, FuelType.diesel]);
      final petrol = groups.first;
      expect(petrol.fuelUnit, FuelUnit.liters);
      expect(petrol.avgPrice, closeTo(110 / 60, 1e-9));
      expect(petrol.minUnitPrice, 1.8);
      expect(petrol.maxUnitPrice, 1.9);
      expect(petrol.refuelCount, 2);
      expect(groups.last.avgPrice, closeTo(1.7, 1e-9));
    });

    test('trend per bucket, gaps are null', () {
      final petrol = _build(data).fuelPrice.dataOrNull!.first;
      expect(petrol.trend, hasLength(12));
      expect(petrol.trend[0], closeTo(110 / 60, 1e-9));
      expect(petrol.trend[1], isNull);
    });

    test('no refuels in P: Empty', () {
      expect(
        _build(_data(vehicles: [vehicleC])).fuelPrice,
        isA<SectionEmpty<List<FuelPriceGroup>>>(),
      );
    });
  });

  group('refuel habits', () {
    final data = _data(
      vehicles: [vehicle('A'), vehicle('B')],
      refuels: [
        refuel('a1', 'A', (2026, 1, 5), liters: 30, totalPrice: 60),
        refuel('a2', 'A', (2026, 1, 15), liters: 20, totalPrice: 40),
        refuel('a3', 'A', (2026, 1, 25), liters: 40, totalPrice: 80),
        refuel('b1', 'B', (2026, 1, 10), liters: 10, totalPrice: 20),
      ],
    );

    test('per vehicle: count, liters, averages, days between', () {
      final habits = _build(
        data,
        period: _januaryPeriod,
      ).refuelHabits.dataOrNull!;
      expect(habits.rows.map((r) => r.vehicle.id), ['A', 'B']);
      final a = habits.rows.first;
      expect(a.count, 3);
      expect(a.liters, 90);
      expect(a.avgLitersPerRefuel, 30);
      expect(a.avgSpendPerRefuel, 60);
      expect(a.avgDaysBetween.dataOrNull, 10);
      expect(
        habits.rows.last.avgDaysBetween,
        const SectionInsufficient<double>(InsufficientReason.oneRefuel),
      );
    });

    test('fleet: count, average spend, liters per fuel unit', () {
      final habits = _build(
        data,
        period: _januaryPeriod,
      ).refuelHabits.dataOrNull!;
      expect(habits.count, 4);
      expect(habits.avgSpendPerRefuel, 50);
      expect(habits.litersByUnit, {FuelUnit.liters: 100.0});
    });

    test('same-day refuels are 0-day gaps', () {
      final sameDay = _data(
        vehicles: [vehicle('A')],
        refuels: [
          refuel('a1', 'A', (2026, 1, 5)),
          refuel('a2', 'A', (2026, 1, 5)),
        ],
      );
      final a = _build(
        sameDay,
        period: _januaryPeriod,
      ).refuelHabits.dataOrNull!;
      expect(a.rows.single.avgDaysBetween.dataOrNull, 0);
    });
  });

  group('spend by service type', () {
    final data = _data(
      vehicles: [vehicle('A'), vehicle('B')],
      serviceTypes: [
        serviceType('t1', 'Tagliando'),
        serviceType('t2', 'Bollo'),
      ],
      services: [
        service('s1', 'A', (2026, 1, 5), typeId: 't1', amount: 100),
        service('s2', 'B', (2026, 1, 6), typeId: 't1', amount: 50),
        service('s3', 'A', (2026, 1, 7), typeId: 't2', amount: 150),
        service('s4', 'A', (2026, 1, 8), typeId: 't9', amount: 30),
        service('s5', 'A', (2025, 1, 8), typeId: 't9', amount: 1000),
      ],
    );

    test('summed across vehicles, total desc then label asc', () {
      final types = _build(
        data,
        period: _januaryPeriod,
      ).serviceTypes.dataOrNull!;
      expect(types.map((t) => t.typeId), ['t2', 't1', 't9']);
      expect(types[1].total, 150);
      expect(types[1].count, 2);
      expect(types[1].share, closeTo(150 / 330, 1e-9));
      expect(types[0].type!.label, 'Bollo');
      expect(types[2].type, isNull);
    });

    test('no services in P: Empty', () {
      expect(
        _build(data, period: ReportPeriod.thisMonth).serviceTypes,
        isA<SectionEmpty<List<ServiceTypeSpend>>>(),
      );
    });
  });

  group('last service per type', () {
    final data = _data(
      vehicles: [
        vehicleC,
        vehicle('B', brand: 'Alfa'),
      ],
      refuels: refuelsC,
      serviceTypes: [
        serviceType('t1', 'Tagliando'),
        serviceType('t2', 'Gomme'),
      ],
      services: [
        ...servicesC,
        service('c-s3', 'C', (2024, 5, 1), typeId: 't2'),
        service('b-s1', 'B', (2026, 6, 1), odometer: 100, typeId: 't1'),
        service('b-s2', 'B', (2026, 6, 1), odometer: 300, typeId: 't1'),
        service('b-s0', 'B', (2027, 1, 10), odometer: 50, typeId: 't2'),
      ],
    );

    test('vehicle C: latest per type, period ignored, date desc', () {
      final rows = _build(
        data,
        vehicleId: 'C',
        period: _januaryPeriod,
      ).lastServices.dataOrNull!;
      expect(rows.map((r) => r.service.id), ['c-s2', 'c-s3']);
      final first = rows.first;
      expect(first.daysSince, _today - day(2026, 1, 20));
      // Current odometer 11 900 (refuel max) − 11 200.
      expect(first.kmSince, 700);
      expect(rows.last.kmSince, isNull);
    });

    test('same-day duplicates: higher odometer wins; future date shows 0', () {
      final rows = _build(data, vehicleId: 'B').lastServices.dataOrNull!;
      expect(rows.map((r) => r.service.id), ['b-s0', 'b-s2']);
      expect(rows.first.daysSince, 0);
      // Current odometer of B is 300, above the 50 of b-s0.
      expect(rows.first.kmSince, 250);
    });

    test('all vehicles: grouped by vehicle name', () {
      final rows = _build(data).lastServices.dataOrNull!;
      expect(rows.map((r) => r.vehicle.id), ['B', 'B', 'C', 'C']);
    });

    test('no services: Empty', () {
      expect(
        _build(_data(vehicles: [vehicleC])).lastServices,
        isA<SectionEmpty<List<LastServiceRow>>>(),
      );
    });
  });

  group('biggest expenses', () {
    final data = _data(
      vehicles: [vehicle('A')],
      serviceTypes: [serviceType('t1', 'Tagliando')],
      refuels: [
        refuel('r1', 'A', (2026, 1, 5), totalPrice: 80, unitPrice: 1.9),
        refuel('r2', 'A', (2026, 1, 10), totalPrice: 80, unitPrice: 1.7),
        refuel('r0', 'A', (2026, 1, 3), totalPrice: 50, unitPrice: 1.9),
      ],
      services: [
        service('s2', 'A', (2026, 1, 5), amount: 200),
        service('s1', 'A', (2026, 1, 5), amount: 200),
      ],
    );

    test('ties: latest date, then highest id', () {
      final top = _build(
        data,
        period: _januaryPeriod,
      ).biggestExpenses.dataOrNull!;
      expect(top.topRefuelByTotal!.refuel.id, 'r2');
      expect(top.topRefuelByUnitPrice!.refuel.id, 'r1');
      expect(top.topService!.service.id, 's2');
      expect(top.topService!.type!.label, 'Tagliando');
      expect(top.topService!.vehicle.id, 'A');
    });

    test('only services: refuel tops are null', () {
      final onlyServices = _data(
        vehicles: [vehicle('A')],
        services: [service('s1', 'A', (2026, 1, 5))],
      );
      final top = _build(
        onlyServices,
        period: _januaryPeriod,
      ).biggestExpenses.dataOrNull!;
      expect(top.topRefuelByTotal, isNull);
      expect(top.topService, isNotNull);
    });
  });

  group('reminders summary', () {
    // Today is 2026-12-28. Vehicle C: bought 2025-06-01, at 11 900 km.
    final types = [serviceType('t1', 'Tagliando'), serviceType('t2', 'Gomme')];
    final services = [
      service('s', 'C', (2026, 1, 20), odometer: 11200, typeId: 't1'),
    ];
    // 11 900 − 11 200 = 700 of 1 000: ok, 300 km left.
    final kmOk = reminder('m1', 'C', 't1', 1000);
    // From the t1 service on 2026-01-20, due 2027-01-20: 342 of 365 days
    // (93.7%), due soon, 23 days left.
    final timeDueSoon = reminder(
      'm4',
      'C',
      't1',
      null,
      interval: (1, IntervalUnit.years),
    );
    final data = _data(
      vehicles: [vehicleC],
      refuels: refuelsC,
      services: services,
      serviceTypes: types,
      reminders: [
        kmOk,
        // No service: 11 900 of 12 000 = 99%: due soon, 100 km left.
        reminder('m2', 'C', 't2', 12000),
        // 11 900 of 10 000: overdue.
        reminder('m3', 'C', 't3', 10000),
        timeDueSoon,
        // No t2 service: from the purchase on 2025-06-01, due 2026-12-01:
        // overdue.
        reminder('m5', 'C', 't2', null, interval: (18, IntervalUnit.months)),
        // 700 of 5 000 km is ok, but 6 months from 2026-01-20 ended on
        // 2026-07-20: overdue.
        reminder('m6', 'C', 't1', 5000, interval: (6, IntervalUnit.months)),
        reminder('orphan', 'Z', 't1', 1000),
      ],
    );

    test('counts km and time thresholds, the worse one per reminder', () {
      final summary = _build(data).reminders.dataOrNull!;
      expect(summary.total, 6);
      expect(summary.overdueCount, 3);
      expect(summary.dueSoonCount, 2);
    });

    test('the next reminder is the most advanced non-overdue one', () {
      final summary = _build(data).reminders.dataOrNull!;
      expect(summary.next!.reminder.id, 'm2');
      expect(summary.next!.progress.km!.remainingKm, 100);
      expect(summary.next!.type!.label, 'Gomme');
    });

    test('a time reminder can be the next one', () {
      final summary = _build(
        _data(
          vehicles: [vehicleC],
          refuels: refuelsC,
          services: services,
          serviceTypes: types,
          reminders: [kmOk, timeDueSoon],
        ),
      ).reminders.dataOrNull!;
      expect(summary.dueSoonCount, 1);
      expect(summary.next!.reminder.id, 'm4');
      expect(summary.next!.progress.time!.dueDate, DateTime.utc(2027, 1, 20));
      expect(summary.next!.progress.time!.daysLeft, 23);
    });

    test('counts time from the report day', () {
      final summary = _build(
        _data(
          vehicles: [vehicleC],
          refuels: refuelsC,
          services: services,
          serviceTypes: types,
          reminders: [timeDueSoon],
        ),
        today: day(2027, 1, 20),
      ).reminders.dataOrNull!;
      expect(summary.overdueCount, 1);
      expect(summary.next, isNull);
    });

    test('a vehicle without purchase date counts from the creation day', () {
      // Vehicle E has no purchase date and no service: one month from
      // 2026-12-15 is 2027-01-15, 13 of 31 days gone.
      final summary = _build(
        _data(
          vehicles: [vehicleE],
          serviceTypes: types,
          reminders: [
            reminder(
              'n1',
              'E',
              't1',
              null,
              interval: (1, IntervalUnit.months),
              created: (2026, 12, 15),
            ),
          ],
        ),
      ).reminders.dataOrNull!;
      expect(summary.overdueCount, 0);
      expect(
        summary.next!.progress.time!.anchorDate,
        DateTime.utc(2026, 12, 15),
      );
      expect(summary.next!.progress.time!.dueDate, DateTime.utc(2027, 1, 15));
      expect(summary.next!.progress.time!.daysLeft, 18);
    });

    test('scope without reminders: Empty', () {
      final report = _build(_data(vehicles: [vehicleC]));
      expect(report.reminders, isA<SectionEmpty<RemindersSummary>>());
    });
  });

  test('a vehicle filter matching no vehicle leaves every section empty', () {
    final report = _build(_f3, vehicleId: 'missing', period: _januaryPeriod);
    expect(report.spend.total, 0);
    expect(report.consumption, isA<SectionEmpty<ConsumptionReport>>());
    expect(report.lastServices, isA<SectionEmpty<List<LastServiceRow>>>());
  });

  test('the report carries the resolved bounds', () {
    expect(_build(_f3).bounds, ReportPeriod.last12Months.resolve(_today));
  });
}
