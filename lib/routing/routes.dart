/// The app's route paths (`docs/04-ui.md` §1).
///
/// Views navigate with these constants and go_router's `context.go` /
/// `context.pop`; only `router.dart` maps them to screens.
abstract final class Routes {
  /// Veicoli, the initial tab.
  static const vehicles = '/vehicles';

  /// Rifornimenti.
  static const refuels = '/refuels';

  /// Manutenzioni.
  static const services = '/services';

  /// Tipologie, a sub-screen of the Manutenzioni tab.
  static const serviceTypes = '$services/$serviceTypesSegment';

  /// The path segment of [serviceTypes] under [services].
  static const serviceTypesSegment = 'types';

  /// Promemoria, a sub-screen of the Manutenzioni tab.
  static const serviceReminders = '$services/$serviceRemindersSegment';

  /// The path segment of [serviceReminders] under [services].
  static const serviceRemindersSegment = 'reminders';

  /// Report.
  static const reports = '/reports';

  /// Impostazioni.
  static const settings = '/settings';

  /// Where the app starts.
  static const initial = vehicles;
}
