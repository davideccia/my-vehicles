import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/notifications/notification_service_local.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(tz_data.initializeTimeZones);

  group('zonedWallClock', () {
    test('keeps the wall-clock fields in the target zone', () {
      final rome = tz.getLocation('Europe/Rome');
      final slot = zonedWallClock(DateTime(2026, 12, 29, 10), rome);
      expect(slot.location, rome);
      expect(
        [slot.year, slot.month, slot.day, slot.hour, slot.minute],
        [2026, 12, 29, 10, 0],
      );
      // CET is UTC+1 in winter.
      expect(slot.toUtc(), DateTime.utc(2026, 12, 29, 9));
    });

    test('ignores the time zone of the input', () {
      final rome = tz.getLocation('Europe/Rome');
      final slot = zonedWallClock(DateTime.utc(2026, 7, 1, 10), rome);
      expect(slot.hour, 10);
      // CEST is UTC+2 in summer.
      expect(slot.toUtc(), DateTime.utc(2026, 7, 1, 8));
    });

    test('stays at 10:00 across a daylight saving change', () {
      final newYork = tz.getLocation('America/New_York');
      final before = zonedWallClock(DateTime(2026, 3, 7, 10), newYork);
      final after = zonedWallClock(DateTime(2026, 3, 9, 10), newYork);
      expect(before.hour, 10);
      expect(after.hour, 10);
      expect(before.toUtc().hour, 15);
      expect(after.toUtc().hour, 14);
    });
  });

  group('maxPending', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('is 64 on iOS and macOS, 400 on Android', () {
      final service = NotificationServiceLocal();
      for (final (platform, max) in [
        (TargetPlatform.iOS, 64),
        (TargetPlatform.macOS, 64),
        (TargetPlatform.android, 400),
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(service.maxPending, max, reason: '$platform');
      }
    });
  });
}
