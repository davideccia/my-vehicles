/// The app's route paths.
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

  /// The query parameter of [serviceReminders] holding the id of the
  /// vehicle the list starts filtered on.
  static const vehicleParameter = 'vehicle';

  /// [serviceReminders] starting filtered on the vehicle [vehicleId] (the
  /// filter stays editable); a notification's tap opens it.
  static String serviceRemindersFor(String vehicleId) => Uri(
    path: serviceReminders,
    queryParameters: {vehicleParameter: vehicleId},
  ).toString();

  /// [location] as a [serviceReminders] location, with or without a
  /// vehicle, or `null` when it is anything else (another path, a scheme
  /// or host, a fragment, or another query parameter).
  ///
  /// Guards the locations that come from outside the app, such as a
  /// notification's payload.
  static String? parseServiceReminders(String location) {
    final uri = Uri.tryParse(location);
    if (uri == null ||
        uri.hasScheme ||
        uri.hasAuthority ||
        uri.hasFragment ||
        uri.path != serviceReminders) {
      return null;
    }
    final query = uri.queryParametersAll;
    if (query.keys.any((key) => key != vehicleParameter)) return null;
    return switch (query[vehicleParameter]) {
      null => serviceReminders,
      [final vehicleId] when vehicleId.isNotEmpty => serviceRemindersFor(
        vehicleId,
      ),
      _ => null,
    };
  }

  /// Report.
  static const reports = '/reports';

  /// Impostazioni.
  static const settings = '/settings';

  /// Where the app starts.
  static const initial = vehicles;
}
