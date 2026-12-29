import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/report_data.dart';
import 'package:my_vehicles/domain/reports/record_days.dart';

import 'report_fixtures.dart';

void main() {
  group('firstRecordDay', () {
    test('is null without refuels and services', () {
      expect(firstRecordDay(ReportData.empty), isNull);
    });

    test('is the earliest refuel or service of any vehicle', () {
      final data = ReportData(
        vehicles: [vehicle('A'), vehicle('B')],
        refuels: [
          refuel('r1', 'A', (2026, 3, 10)),
          refuel('r2', 'B', (2025, 7, 2)),
        ],
        services: [service('s1', 'A', (2025, 9, 1))],
        serviceTypes: const [],
        reminders: const [],
      );
      expect(firstRecordDay(data), day(2025, 7, 2));
    });

    test('counts services too', () {
      final data = ReportData(
        vehicles: [vehicle('A')],
        refuels: [refuel('r1', 'A', (2026, 3, 10))],
        services: [service('s1', 'A', (2024, 1, 5))],
        serviceTypes: const [],
        reminders: const [],
      );
      expect(firstRecordDay(data), day(2024, 1, 5));
    });
  });
}
