import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'notification_service.dart';

/// The [tz.TZDateTime] in [location] with the wall-clock fields of [local]
/// (year to millisecond), whatever the time zone of [local] itself.
///
/// So a 10:00 slot stays at 10:00 in [location], across daylight saving
/// changes too.
tz.TZDateTime zonedWallClock(DateTime local, tz.Location location) =>
    tz.TZDateTime(
      location,
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
      local.second,
      local.millisecond,
    );

/// A [NotificationService] over `flutter_local_notifications`, for Android,
/// iOS and macOS.
///
/// Notifications go to one Android channel ([channelId]) and one group
/// ([groupKey]) so the system bundles them, with the brand symbol as small
/// icon. Daily repeats use inexact alarms
/// ([AndroidScheduleMode.inexactAllowWhileIdle]): no exact-alarm
/// permission is needed.
class NotificationServiceLocal implements NotificationService {
  /// Creates the service over [plugin], the shared plugin instance when
  /// omitted.
  NotificationServiceLocal({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  /// The id of the Android notification channel.
  static const channelId = 'overdue_reminders';

  /// The key grouping every notification (Android group, iOS/macOS thread).
  static const groupKey = 'com.davideccia.myvehicles.OVERDUE_REMINDERS';

  /// The Android drawable used as notification small icon.
  static const smallIcon = 'ic_stat_notification';

  final FlutterLocalNotificationsPlugin _plugin;
  final _taps = StreamController<String>.broadcast();
  Future<void>? _pluginReady;
  String _channelName = channelId;
  String _channelDescription = '';

  @override
  bool get isSupported => true;

  /// 64 on iOS and macOS (the system keeps only the 64 soonest), 400 on
  /// Android (under its limit of 500 alarms per app).
  @override
  int get maxPending => switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => 64,
    _ => 400,
  };

  @override
  Future<void> initialize({
    required String channelName,
    required String channelDescription,
  }) async {
    _channelName = channelName;
    _channelDescription = channelDescription;
    await (_pluginReady ??= _initializePlugin());
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDescription,
      ),
    );
    await _refreshLocalTimeZone();
  }

  Future<void> _initializePlugin() async {
    tz_data.initializeTimeZones();
    // Permissions are asked explicitly by requestPermission, never at init.
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(smallIcon),
        iOS: darwin,
        macOS: darwin,
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) _taps.add(payload);
      },
    );
  }

  /// Sets `tz.local` to the device time zone; keeps the previous one when
  /// the device reports a zone missing from the database.
  Future<void> _refreshLocalTimeZone() async {
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on tz.LocationNotFoundException catch (error) {
      developer.log(
        'Unknown device time zone, keeping ${tz.local.name}',
        name: 'NotificationServiceLocal',
        error: error,
      );
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  MacOSFlutterLocalNotificationsPlugin? get _macOS => _plugin
      .resolvePlatformSpecificImplementation<
        MacOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> requestPermission() async {
    if (_android case final android?) {
      return await android.requestNotificationsPermission() ?? false;
    }
    if (_ios case final ios?) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    if (_macOS case final macOS?) {
      return await macOS.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return false;
  }

  @override
  Future<bool> hasPermission() async {
    if (_android case final android?) {
      return await android.areNotificationsEnabled() ?? false;
    }
    if (_ios case final ios?) {
      return (await ios.checkPermissions())?.isEnabled ?? false;
    }
    if (_macOS case final macOS?) {
      return (await macOS.checkPermissions())?.isEnabled ?? false;
    }
    return false;
  }

  @override
  Future<Set<int>> pendingIds() async => {
    for (final request in await _plugin.pendingNotificationRequests())
      request.id,
  };

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime firstSlotLocal,
  }) => _schedule(
    id: id,
    title: title,
    body: body,
    payload: payload,
    slotLocal: firstSlotLocal,
    // Android moves the date to the next matching time from now; iOS and
    // macOS keep only the time of day.
    matchDateTimeComponents: DateTimeComponents.time,
  );

  @override
  Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime slotLocal,
  }) => _schedule(
    id: id,
    title: title,
    body: body,
    payload: payload,
    slotLocal: slotLocal,
  );

  Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime slotLocal,
    DateTimeComponents? matchDateTimeComponents,
  }) => _plugin.zonedSchedule(
    id: id,
    title: title,
    body: body,
    payload: payload,
    scheduledDate: zonedWallClock(slotLocal, tz.local),
    matchDateTimeComponents: matchDateTimeComponents,
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        _channelName,
        channelDescription: _channelDescription,
        groupKey: groupKey,
        icon: smallIcon,
      ),
      iOS: const DarwinNotificationDetails(threadIdentifier: groupKey),
      macOS: const DarwinNotificationDetails(threadIdentifier: groupKey),
    ),
  );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    final payload = details.notificationResponse?.payload;
    return payload == null || payload.isEmpty ? null : payload;
  }
}
