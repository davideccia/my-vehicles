import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/report_data.dart';
import 'package:my_vehicles/domain/models/report_filter.dart';
import 'package:my_vehicles/domain/models/report_period.dart';
import 'package:my_vehicles/domain/reports/build_report.dart';

import '../reports/report_fixtures.dart';

final _today = day(2026, 12, 28);

Report _build(ReportData data, ReportPeriod period, {String? vehicleId}) =>
    buildReport(
      data,
      ReportFilter(vehicleId: vehicleId, period: period),
      _today,
    );

void main() {
  group('Report.effectiveBounds', () {
    final data = ReportData(
      vehicles: [vehicle('A'), vehicle('B')],
      refuels: [
        refuel('r1', 'A', (2021, 3, 10)),
        refuel('r2', 'B', (2019, 7, 4)),
      ],
      services: [service('s1', 'A', (2022, 5, 1))],
      serviceTypes: const [],
      reminders: const [],
    );

    test('a bounded period is its own bounds', () {
      expect(
        _build(data, ReportPeriod.last12Months).effectiveBounds,
        period((2026, 1, 1), (2026, 12, 28)),
      );
    });

    test('all time: from the earliest record in vehicle scope to today', () {
      expect(
        _build(data, ReportPeriod.allTime).effectiveBounds,
        PeriodBounds(from: day(2019, 7, 4), to: _today),
      );
      expect(
        _build(data, ReportPeriod.allTime, vehicleId: 'A').effectiveBounds,
        PeriodBounds(from: day(2021, 3, 10), to: _today),
      );
    });

    test('all time ends on a record dated after today', () {
      final future = ReportData(
        vehicles: [vehicle('A')],
        refuels: [
          refuel('r1', 'A', (2026, 6, 1)),
          refuel('r2', 'A', (2027, 2, 3)),
        ],
        services: const [],
        serviceTypes: const [],
        reminders: const [],
      );
      expect(
        _build(future, ReportPeriod.allTime).effectiveBounds,
        PeriodBounds(from: day(2026, 6, 1), to: day(2027, 2, 3)),
      );
    });

    test('all time without records has no effective bounds', () {
      expect(
        _build(ReportData.empty, ReportPeriod.allTime).effectiveBounds,
        isNull,
      );
    });
  });
}
