import 'dart:ui' show Locale;

import '../../domain/epoch_day.dart';
import '../../domain/formatters.dart';
import '../../domain/reminder_notifications.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/result.dart';
import '../services/notifications/notification_service.dart';
import 'guarded.dart';
import 'reminder_notification_repository.dart';

/// [ReminderNotificationRepository] over the device [NotificationService].
///
/// A tap leads to the reminders screen filtered on the reminder's vehicle.
class ReminderNotificationRepositoryLocal
    implements ReminderNotificationRepository {
  /// Creates the repository over `service`.
  ///
  /// `remindersPath` is the reminders screen's route: a notification's
  /// payload is `<remindersPath>?vehicle=<vehicleId>`. [clock] reads the
  /// local time, `DateTime.now` when omitted.
  ReminderNotificationRepositoryLocal({
    required this._service,
    required this._remindersPath,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// The local hour of every notification slot.
  static const slotHour = 10;

  final NotificationService _service;
  final String _remindersPath;
  final DateTime Function() _clock;

  @override
  bool get isSupported => _service.isSupported;

  @override
  Future<Result<void>> initialize({required String locale}) => guarded(() {
    final l10n = _l10n(locale);
    return _service.initialize(
      channelName: l10n.notificationChannelName,
      channelDescription: l10n.notificationChannelDescription,
    );
  });

  @override
  Future<Result<bool>> requestPermission() =>
      guarded(_service.requestPermission);

  @override
  Future<Result<bool>> hasPermission() => guarded(_service.hasPermission);

  @override
  Future<Result<void>> apply(
    List<PlannedReminderNotification> plan, {
    required String locale,
  }) => guarded(() async {
    final language = _language(locale);
    final l10n = lookupAppLocalizations(Locale(language));
    final formatters = Formatters(language);
    final now = _clock();
    final pending = await _service.pendingIds();
    final planned = <int>{};
    for (final notification in plan) {
      planned.add(notification.notificationId);
      await _service.scheduleDaily(
        id: notification.notificationId,
        title: l10n.notificationOverdueTitle(notification.serviceTypeName),
        body: _body(notification, l10n, formatters),
        payload:
            '$_remindersPath?vehicle='
            '${Uri.encodeQueryComponent(notification.vehicleId)}',
        firstSlotLocal: _firstSlot(notification.firstDay, now),
      );
    }
    for (final id in pending.difference(planned)) {
      await _service.cancel(id);
    }
  });

  @override
  Future<Result<void>> cancelAll() => guarded(_service.cancelAll);

  @override
  Stream<String> get taps => _service.taps;

  @override
  Future<Result<String?>> launchPayload() => guarded(_service.launchPayload);

  /// The supported language of the stored [locale]: `en`, else `it`.
  static String _language(String locale) =>
      locale.toLowerCase().startsWith('en') ? 'en' : 'it';

  static AppLocalizations _l10n(String locale) =>
      lookupAppLocalizations(Locale(_language(locale)));

  /// `Brand Model PLATE: ‹overdue parts›`, without day counters.
  static String _body(
    PlannedReminderNotification notification,
    AppLocalizations l10n,
    Formatters formatters,
  ) {
    final PlannedReminderNotification(
      :vehicleBrand,
      :vehicleModel,
      :vehiclePlate,
      :overdueByKm,
      :dueDate,
    ) = notification;
    final km = overdueByKm == null
        ? null
        : l10n.notificationOverdueKm(formatters.distance(overdueByKm));
    final date = dueDate == null
        ? null
        : l10n.notificationOverdueDate(formatters.date(dueDate));
    final details = switch ((km, date)) {
      (final km?, final date?) => l10n.notificationOverdueBoth(km, date),
      (final km?, null) => km,
      (null, final date?) => date,
      // The plan always sets at least one threshold.
      (null, null) => '',
    };
    final vehicle = [
      vehicleBrand,
      vehicleModel,
      vehiclePlate,
    ].where((part) => part.isNotEmpty).join(' ');
    return l10n.notificationOverdueBody(vehicle, details);
  }

  /// The first [slotHour] local slot on epoch day [firstDay] or later that
  /// is strictly after [now].
  static DateTime _firstSlot(int firstDay, DateTime now) {
    final day = fromEpochDay(firstDay);
    var slot = DateTime(day.year, day.month, day.day, slotHour);
    while (!slot.isAfter(now)) {
      slot = DateTime(slot.year, slot.month, slot.day + 1, slotHour);
    }
    return slot;
  }
}
