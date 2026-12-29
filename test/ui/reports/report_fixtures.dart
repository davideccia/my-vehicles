// Fixtures shared by the Reports UI tests: the domain builders (dates as
// (year, month, day), everything else defaulted) plus ready-made vehicles,
// service types and monthly buckets for the section widgets.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';

import '../../domain/reports/report_fixtures.dart';

export '../../domain/reports/report_fixtures.dart';

/// A petrol Fiat Panda.
const panda = Vehicle(
  id: 'v1',
  plateNumber: 'AA000AA',
  brand: 'Fiat',
  model: 'Panda',
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
  color: '#FF0000',
);

/// A diesel Volkswagen Golf.
const golf = Vehicle(
  id: 'v2',
  plateNumber: 'BB111BB',
  brand: 'Volkswagen',
  model: 'Golf',
  year: 2018,
  fuelType: FuelType.diesel,
  fuelUnit: FuelUnit.liters,
  color: '#0000FF',
);

const oilChange = VehicleServiceType(
  id: 't1',
  icon: 'oil_barrel',
  label: 'Cambio olio',
);

const tyres = VehicleServiceType(id: 't2', icon: 'tire_repair', label: 'Gomme');

/// The monthly bucket of [year]-[month], first to last day.
ReportBucket monthBucket(int year, int month) => ReportBucket(
  year: year,
  month: month,
  from: day(year, month, 1),
  to: day(year, month + 1, 1) - 1,
);

/// Monthly buckets from January 2026, [count] months.
BucketPlan monthlyPlan(int count) => BucketPlan(
  granularity: BucketGranularity.month,
  buckets: [for (var m = 1; m <= count; m++) monthBucket(2026, m)],
);

/// The phone window the section tests lay out in.
const phoneSize = Size(360, 800);

/// Whether [above] is laid out above [below].
void expectAbove(WidgetTester tester, Finder above, Finder below) {
  expect(tester.getTopLeft(above).dy, lessThan(tester.getTopLeft(below).dy));
}
