/// Schedules the app's local notifications on the device.
///
/// Stateless wrapper over the platform's notification API: callers decide
/// what to schedule; the service only talks to the OS. Pick the
/// implementation for the running platform with `createNotificationService`.
abstract interface class NotificationService {
  /// Whether the platform supports daily scheduled notifications.
  ///
  /// When `false` every other member is a no-op: nothing is scheduled, no
  /// permission is granted and no tap is ever reported.
  bool get isSupported;

  /// The most notifications the platform keeps scheduled at once: 64 on
  /// iOS and macOS, a margin under Android's alarm limit there, 0 when
  /// unsupported.
  int get maxPending;

  /// Prepares the service; call it before any other member except
  /// [isSupported].
  ///
  /// Registers the notification channel under the localized [channelName]
  /// and [channelDescription] (shown in the system settings) and sets the
  /// local time zone from the device. Safe to call again: later calls
  /// update the channel texts and re-read the time zone (e.g. on resume).
  Future<void> initialize({
    required String channelName,
    required String channelDescription,
  });

  /// Asks the user for the permission to show notifications, returning
  /// whether it is granted.
  Future<bool> requestPermission();

  /// Whether the app may show notifications, without asking the user.
  Future<bool> hasPermission();

  /// The ids of the notifications scheduled and not yet cancelled.
  Future<Set<int>> pendingIds();

  /// Schedules notification [id] daily at the wall-clock time of
  /// [firstSlotLocal], in the device's time zone.
  ///
  /// The platforms keep only the time of day of [firstSlotLocal]: the
  /// first fire is the next such time from now, whatever its date, so
  /// pass the next slot (use [scheduleOnce] for a later day).
  /// [firstSlotLocal] is read as local wall-clock fields (its time zone
  /// flag is ignored). Scheduling an [id] again replaces it. A tap reports
  /// [payload] on [taps], or through [launchPayload] when it launches the
  /// app.
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime firstSlotLocal,
  });

  /// Schedules notification [id] once, at the wall-clock date and time of
  /// [slotLocal] in the device's time zone.
  ///
  /// [slotLocal] is read as local wall-clock fields, like
  /// [scheduleDaily]'s; replacing, taps and payload work the same way.
  Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime slotLocal,
  });

  /// Cancels notification [id], scheduled or shown.
  Future<void> cancel(int id);

  /// Cancels every notification of the app, scheduled or shown.
  Future<void> cancelAll();

  /// The payloads of the notifications tapped while the app is running.
  Stream<String> get taps;

  /// The payload of the notification whose tap launched the app, or `null`
  /// when the app was launched otherwise.
  Future<String?> launchPayload();
}

/// A [NotificationService] for platforms without daily scheduled
/// notifications (web, Linux, Windows): unsupported, does nothing.
class const NoopNotificationService() implements NotificationService {
  @override
  bool get isSupported => false;

  @override
  int get maxPending => 0;

  @override
  Future<void> initialize({
    required String channelName,
    required String channelDescription,
  }) async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<bool> hasPermission() async => false;

  @override
  Future<Set<int>> pendingIds() async => const {};

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime firstSlotLocal,
  }) async {}

  @override
  Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required String payload,
    required DateTime slotLocal,
  }) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Stream<String> get taps => const Stream.empty();

  @override
  Future<String?> launchPayload() async => null;
}
