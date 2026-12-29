import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/notifications/notification_service.dart';
import 'package:my_vehicles/data/services/notifications/notification_service_factory.dart';
import 'package:my_vehicles/data/services/notifications/notification_service_local.dart';

void main() {
  group('createNotificationService', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    ]) {
      test('uses the plugin on ${platform.name}', () {
        debugDefaultTargetPlatformOverride = platform;
        final service = createNotificationService(isWeb: false);
        expect(service, isA<NotificationServiceLocal>());
        expect(service.isSupported, isTrue);
      });
    }

    for (final platform in [
      TargetPlatform.linux,
      TargetPlatform.windows,
      TargetPlatform.fuchsia,
    ]) {
      test('is a no-op on ${platform.name}', () {
        debugDefaultTargetPlatformOverride = platform;
        final service = createNotificationService(isWeb: false);
        expect(service, isA<NoopNotificationService>());
        expect(service.isSupported, isFalse);
      });
    }

    test('is a no-op on the web, whatever the target platform', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(
        createNotificationService(isWeb: true),
        isA<NoopNotificationService>(),
      );
    });
  });

  group('NoopNotificationService', () {
    const service = NoopNotificationService();

    test('grants nothing and reports nothing', () async {
      await service.initialize(channelName: 'n', channelDescription: 'd');
      await service.scheduleDaily(
        id: 1,
        title: 't',
        body: 'b',
        payload: 'p',
        firstSlotLocal: DateTime(2026, 12, 29, 10),
      );
      await service.scheduleOnce(
        id: 2,
        title: 't',
        body: 'b',
        payload: 'p',
        slotLocal: DateTime(2027, 1, 5, 10),
      );
      expect(service.maxPending, 0);
      expect(await service.requestPermission(), isFalse);
      expect(await service.hasPermission(), isFalse);
      expect(await service.pendingIds(), isEmpty);
      expect(await service.launchPayload(), isNull);
      expect(await service.taps.isEmpty, isTrue);
    });
  });
}
