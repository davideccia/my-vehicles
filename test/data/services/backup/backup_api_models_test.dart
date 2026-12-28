import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/backup/backup_api_models.dart';
import 'package:my_vehicles/domain/models/dashboard_stats.dart';

void main() {
  group('PingResponse.fromJson', () {
    test('reads status and timestamp, ignoring other keys', () {
      final ping = PingResponse.fromJson({
        'status': 'ok',
        'schema_version': '6',
        'timestamp': '2026-12-27T10:00:00.000Z',
      });

      expect(ping.status, 'ok');
      expect(ping.timestamp, '2026-12-27T10:00:00.000Z');
    });

    test('throws a FormatException without a timestamp', () {
      expect(
        () => PingResponse.fromJson({'status': 'ok'}),
        throwsFormatException,
      );
    });
  });

  group('DashboardStatsResponse.fromJson', () {
    test('reads the snake_case counts under data', () {
      final response = DashboardStatsResponse.fromJson({
        'data': {
          'vehicles': 1,
          'refuels': 2,
          'services': 3,
          'service_types': 4,
          'service_reminders': 5,
        },
      });

      expect(
        response.stats,
        const DashboardStats(
          vehicles: 1,
          refuels: 2,
          services: 3,
          serviceTypes: 4,
          serviceReminders: 5,
        ),
      );
    });

    test('throws a FormatException on a missing or non-int count', () {
      expect(
        () => DashboardStatsResponse.fromJson({
          'data': {'vehicles': 1, 'refuels': 2},
        }),
        throwsFormatException,
      );
      expect(
        () => DashboardStatsResponse.fromJson({
          'data': {
            'vehicles': '1',
            'refuels': 2,
            'services': 3,
            'service_types': 4,
            'service_reminders': 5,
          },
        }),
        throwsFormatException,
      );
    });
  });

  group('TableUploadResult.fromJson', () {
    test('reads upserted_count and deleted_count', () {
      final result = TableUploadResult.fromJson({
        'upserted_count': 7,
        'deleted_count': 2,
      });

      expect(result.upsertedCount, 7);
      expect(result.deletedCount, 2);
    });

    test('deleted_count defaults to 0', () {
      final result = TableUploadResult.fromJson({'upserted_count': 7});

      expect(result.upsertedCount, 7);
      expect(result.deletedCount, 0);
    });

    test('throws a FormatException without upserted_count', () {
      expect(
        () => TableUploadResult.fromJson({'deleted_count': 1}),
        throwsFormatException,
      );
    });
  });

  group('TableDownload.fromJson', () {
    test('reads the rows under data', () {
      final download = TableDownload.fromJson({
        'version': '6',
        'data': [
          {'id': 'a', 'icon': 'oil', 'label': 'Olio'},
        ],
      });

      expect(download.rows, [
        {'id': 'a', 'icon': 'oil', 'label': 'Olio'},
      ]);
    });

    test('a missing or null data is an empty table', () {
      expect(TableDownload.fromJson({'version': '6'}).rows, isEmpty);
      expect(
        TableDownload.fromJson({'version': '6', 'data': null}).rows,
        isEmpty,
      );
    });

    test('throws a FormatException on a row that is not an object', () {
      expect(
        () => TableDownload.fromJson({
          'data': [1],
        }),
        throwsFormatException,
      );
      expect(
        () => TableDownload.fromJson({'data': 'x'}),
        throwsFormatException,
      );
    });
  });
}
