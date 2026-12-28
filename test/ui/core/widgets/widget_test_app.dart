import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';

/// Pumps [child] in a light-themed app in [locale] (Italian by default),
/// inside a padded [Scaffold] body.
Future<void> pumpInApp(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('it'),
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    locale: locale,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: appSupportedLocales,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);
