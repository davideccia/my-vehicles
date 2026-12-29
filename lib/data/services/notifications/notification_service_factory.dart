import 'package:flutter/foundation.dart';

import 'notification_service.dart';
import 'notification_service_local.dart';

/// The [NotificationService] for the running platform.
///
/// Android, iOS and macOS get the plugin-backed [NotificationServiceLocal];
/// web, Linux, Windows and Fuchsia, which can't repeat a scheduled
/// notification daily, get the [NoopNotificationService]. [isWeb] is only
/// overridden by tests.
NotificationService createNotificationService({bool isWeb = kIsWeb}) {
  if (isWeb) return const NoopNotificationService();
  return switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.macOS => NotificationServiceLocal(),
    TargetPlatform.linux ||
    TargetPlatform.windows ||
    TargetPlatform.fuchsia => const NoopNotificationService(),
  };
}
