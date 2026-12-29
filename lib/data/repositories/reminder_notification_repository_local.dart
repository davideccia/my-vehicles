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
  /// `payloadFor` builds a notification's payload, the route location of
  /// the reminders screen filtered on the reminder's vehicle, from the
  /// vehicle id.
  ReminderNotificationRepositoryLocal({
    required this._service,
    required this._payloadFor,
  });

  final NotificationService _service;
  final String Function(String vehicleId) _payloadFor;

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
    final pending = await _service.pendingIds();
    final planned = <int>{};
    for (final (:notification, :slot) in _capped(plan, _service.maxPending)) {
      planned.add(slot.notificationId);
      final title = l10n.notificationOverdueTitle(notification.serviceTypeName);
      final body = _body(notification, l10n, formatters);
      final payload = _payloadFor(notification.vehicleId);
      final slotLocal = _slotLocal(slot.day);
      if (notification.repeatsDaily) {
        await _service.scheduleDaily(
          id: slot.notificationId,
          title: title,
          body: body,
          payload: payload,
          firstSlotLocal: slotLocal,
        );
      } else {
        await _service.scheduleOnce(
          id: slot.notificationId,
          title: title,
          body: body,
          payload: payload,
          slotLocal: slotLocal,
        );
      }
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

  /// The slots of [plan] to schedule, at most [max]: the daily repeats
  /// first, then the one-shots by day (plan order within a day).
  static List<
    ({
      PlannedReminderNotification notification,
      ({int notificationId, int day}) slot,
    })
  >
  _capped(List<PlannedReminderNotification> plan, int max) {
    final daily = [
      for (final notification in plan)
        if (notification.repeatsDaily)
          for (final slot in notification.slots)
            (notification: notification, slot: slot),
    ];
    // List.sort is not stable: index each one-shot to keep plan order.
    final oneShots =
        [
          for (final (index, notification) in plan.indexed)
            if (!notification.repeatsDaily)
              for (final slot in notification.slots)
                (index: index, notification: notification, slot: slot),
        ]..sort(
          (a, b) => switch (a.slot.day.compareTo(b.slot.day)) {
            0 => a.index.compareTo(b.index),
            final byDay => byDay,
          },
        );
    return [
      ...daily,
      for (final (:notification, :slot, index: _) in oneShots)
        (notification: notification, slot: slot),
    ].take(max).toList();
  }

  /// The [notificationSlotHour] local slot of epoch day [day].
  static DateTime _slotLocal(int day) {
    final date = fromEpochDay(day);
    return DateTime(date.year, date.month, date.day, notificationSlotHour);
  }
}
