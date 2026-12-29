import '../../domain/reminder_notifications.dart';
import '../../utils/result.dart';

/// The daily notifications of overdue service reminders on this device.
///
/// Turns a plan of [PlannedReminderNotification]s into scheduled local
/// notifications (text in the app language, at 10:00 local time) and
/// reports the taps on them.
abstract interface class ReminderNotificationRepository {
  /// Whether this platform can schedule daily notifications; when `false`
  /// every other member does nothing.
  bool get isSupported;

  /// Prepares the notifications, with the channel texts in [locale].
  ///
  /// Call it before the first [apply] and again when the app resumes: it
  /// also re-reads the device time zone.
  Future<Result<void>> initialize({required String locale});

  /// Asks the user for the notification permission; the value says whether
  /// it is granted.
  Future<Result<bool>> requestPermission();

  /// Whether the notification permission is granted, without asking.
  Future<Result<bool>> hasPermission();

  /// Makes the scheduled notifications match [plan], with texts in
  /// [locale] (`it` or `en`; anything else reads as `it`).
  ///
  /// Every slot of the plan is (re)scheduled at 10:00 local time of its
  /// day, daily or once as planned, up to the platform's limit of pending
  /// notifications (daily ones first, then one-shots by day); the pending
  /// ones no longer planned are cancelled. Notifications still planned
  /// stay in the tray.
  Future<Result<void>> apply(
    List<PlannedReminderNotification> plan, {
    required String locale,
  });

  /// Cancels every notification, scheduled or shown.
  Future<Result<void>> cancelAll();

  /// The route locations of the notifications tapped while the app runs.
  Stream<String> get taps;

  /// The route location of the notification whose tap launched the app,
  /// or `null` when the app was launched otherwise.
  Future<Result<String?>> launchPayload();
}
