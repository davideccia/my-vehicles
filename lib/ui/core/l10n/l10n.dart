import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

export '../../../l10n/app_localizations.dart';

/// Localization delegates for `MaterialApp.localizationsDelegates`.
///
/// Use this instead of the generated
/// `AppLocalizations.localizationsDelegates`: that list takes
/// `GlobalMaterialLocalizations` from `flutter_localizations`, which serves
/// the `package:flutter/material.dart` localizations, while the app's
/// widgets come from `material_ui` and look up its own
/// `MaterialLocalizations`.
const List<LocalizationsDelegate<Object?>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

/// Locales for `MaterialApp.supportedLocales`, Italian first.
///
/// Flutter falls back to the first supported locale when the device locale
/// matches none, and the generated `AppLocalizations.supportedLocales` is
/// sorted alphabetically (English first), so use this list to keep Italian
/// the default.
const List<Locale> appSupportedLocales = [Locale('it'), Locale('en')];

/// Short access to the app strings: `context.l10n.navVehicles`.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
