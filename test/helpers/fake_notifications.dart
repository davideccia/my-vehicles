import 'dart:async';

import 'package:my_vehicles/data/services/notifications/notification_service.dart';

/// One call to [FakeNotificationService.scheduleDaily] (`daily` `true`)
/// or [FakeNotificationService.scheduleOnce] (`daily` `false`).
typedef ScheduledNotification = ({
  int id,
  String title,
  String body,
  String payload,
  DateTime slotLocal,
  bool daily,
});

/// In-memory [NotificationService] that records what is scheduled.
///
/// Supported by default; [pending] holds the scheduled ids as the platform
/// would (scheduling an id again replaces it).
class FakeNotificationService implements NotificationService {
  FakeNotificationService({this.isSupported = true, this.maxPending = 400});

  @override
  final bool isSupported;

  @override
  final int maxPending;

  /// Whether the OS permission is granted ([hasPermission]).
  bool permissionGranted = false;

  /// What [requestPermission] grants when the user is asked.
  bool grantOnRequest = true;

  /// The payload [launchPayload] returns.
  String? launch;

  /// The scheduled notifications by id.
  final pending = <int, ScheduledNotification>{};

  /// The channel texts of each [initialize] call.
  final initializations = <({String name, String description})>[];

  /// The ids passed to [cancel], in order.
  final cancelled = <int>[];

  /// How many times [cancelAll] ran.
  int cancelAllCount = 0;

  /// How many times [requestPermission] ran.
  int permissionRequests = 0;

  final _taps = StreamController<String>.broadcast();

  /// Reports a tap on a notification with [payload].
  void tap(String payload) => _taps.add(payload);

  @override
  Future<void> initialize({
    required String channelName,
    required String channelDescription,
  }) async =>
      initializations.add((name: channelName, description: channelDescription));

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    if (grantOnRequest) permissionGranted = true;
    return permissionGranted;
  }

  @override
  Future<bool> hasPermission() async => permissionGranted;

  @override
  Future<Set<int>> pendingIds() async => pending.keys.toSet();

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime firstSlotLocal,
  }) async => pending[id] = (
    id: id,
    title: title,
    body: body,
    payload: payload,
    slotLocal: firstSlotLocal,
    daily: true,
  );

  @override
  Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime slotLocal,
  }) async => pending[id] = (
    id: id,
    title: title,
    body: body,
    payload: payload,
    slotLocal: slotLocal,
    daily: false,
  );

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    pending.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
    pending.clear();
  }

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> launchPayload() async => launch;
}
